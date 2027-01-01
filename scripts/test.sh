#!/bin/bash
# Fixed standalone tap gate. Static checks are offline; install mode lets CI
# exercise Homebrew's own resolver, downloader, installer, and Formula tests.

set -euo pipefail

_AFDATA_BASH_SOURCE="$("${AFDATA_BIN:-afdata}" shell bash)"
# shellcheck source=/dev/stdin
source /dev/stdin <<<"$_AFDATA_BASH_SOURCE"
unset _AFDATA_BASH_SOURCE

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

args=""
afdata_resolve args --spec-file - --spec-format yaml -- "$@" <<'YAML'
name: scripts/test.sh
about: Check the formulas, and install them the way a user does
args:
  - id: test_mode
    positional: true
    value_name: MODE
    type: enum
    values: [static, install, all]
    default: all
    about: Test mode; static is offline
  - id: formula
    positional: true
    value_name: FORMULA
    default: ""
    about: "Install only this formula, as Formula/NAME.rb"
YAML
MODE="" FORMULA_FILTER=""
afdata_arg MODE "$args" test_mode
afdata_arg FORMULA_FILTER "$args" formula ""

run_static() {
  local formula output
  # validate.py reports one plain line; it becomes the error here.
  output="$(python3 "$ROOT/scripts/validate.py" 2>&1)" || \
    afdata_error formula_invalid "A formula or the README is invalid" --field output --text="$output"
  for formula in "$ROOT"/Formula/*.rb; do
    output="$(ruby -c "$formula" 2>&1)" || \
      afdata_error formula_syntax_invalid "A formula is not valid Ruby" \
        --field path --text="$formula" --field output --text="$output"
  done
}

# Homebrew refuses a formula given as a path outside a tap — `brew install
# ./Formula/hypha.rb` is rejected outright, which is what this checkout is.
# So the checkout is linked into Homebrew's own tap directory under the name it
# is published as, and every formula is then installed the way a user installs
# it: `<organization>/tap/<formula>`. That also makes the tap prefix in the README
# part of what is tested rather than an assumption.
# The organization is the one the formulas point at, so the tap name follows the
# published repository instead of being written down here.
ORG=""
for formula in "$ROOT"/Formula/*.rb; do
  formula_org="$(afdata_cli text find "$formula" --regex \
    --text='(?m)^  homepage "https://github\.com/([^/"]+)/' --capture 1 --count 1 --raw)" || exit 1
  case "$formula_org" in
    "" | *[!A-Za-z0-9._-]*) afdata_error formula_organization_invalid "The GitHub organization of a formula is not usable" --field path --text="$formula" ;;
  esac
  if [ -n "$ORG" ] && [ "$ORG" != "$formula_org" ]; then
    afdata_error formula_organization_mixed "Formulas must name exactly one GitHub organization" \
      --field organization --text="$ORG" --field other_organization --text="$formula_org"
  fi
  ORG="$formula_org"
done
TAP="$ORG/tap"

# The link this run created, and empty when it adopted one that was already
# there, so a link this script did not make is never a link it deletes. Global
# because the EXIT trap below reads it after every function has returned.
TAP_LINK=""

# Removed however this ends, so a failed install does not leave a link into a
# working tree behind on a developer's machine. Guarded because the trap is
# armed for the whole script and static mode never sets it.
#
# No --under here or below: afdata refuses a bound that the link's target lies
# outside of, and this link exists to point out of Homebrew's directory. Only
# the link itself is removed, never what it points at.
remove_tap_link() {
  if [ -n "$TAP_LINK" ] && [ -L "$TAP_LINK" ]; then
    afdata_cli file remove "$TAP_LINK" >/dev/null || true
    TAP_LINK=""
  fi
}
trap remove_tap_link EXIT

tap_link() {
  local repository taps target existing root
  repository="$(brew --repository)" || \
    afdata_error homebrew_repository_unknown "Homebrew did not name its repository"
  taps="$repository/Library/Taps/$ORG"
  target="$taps/homebrew-tap"
  root="$(cd -P "$ROOT" && pwd -P)"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    afdata_error tap_exists "The tap is already installed; this gate will not replace it" \
      --hint "run \`brew untap $TAP\` first, or run install mode in CI" --field tap --text="$TAP"
  fi
  if [ -L "$target" ] && [ -e "$target" ]; then
    # CI's setup-homebrew links the checkout in under this exact name before
    # this script runs, and removes it again in its own post step. Removing it
    # here made that step fail with "No such file or directory" on a run whose
    # every formula had installed, tested and audited cleanly — so the link is
    # adopted, and its owner keeps the job of taking it away.
    existing="$(cd -P "$target" 2>/dev/null && pwd -P)" || existing=""
    if [ "$existing" != "$root" ]; then
      afdata_error tap_link_foreign "The tap is linked to another path; this gate will not retarget it" \
        --field tap --text="$TAP" --field linked_path --text="$existing"
    fi
    return 0
  fi
  mkdir -p "$taps" || \
    afdata_error tap_link_failed "The tap directory could not be created" --field path --text="$taps"
  # A dangling link is this gate's own leftover from a run that died before its
  # cleanup, so replacing it is safe and it becomes ours again.
  if [ -L "$target" ]; then
    afdata_step file remove "$target"
  fi
  ln -s "$ROOT" "$target" || \
    afdata_error tap_link_failed "The tap link could not be created" --field path --text="$target"
  TAP_LINK="$target"
}

run_install() {
  local formula failed_count=0
  command -v brew >/dev/null 2>&1 || \
    afdata_error homebrew_missing "Homebrew is required for install mode"
  tap_link

  if [ -n "$FORMULA_FILTER" ]; then
    formula="$ROOT/$FORMULA_FILTER"
    [ -f "$formula" ] || \
      afdata_error formula_missing "Formula not found" --field path --text="$FORMULA_FILTER"
    install_formula "$(basename "$formula" .rb)" || failed_count=1
  else
    for formula in "$ROOT"/Formula/*.rb; do
      install_formula "$(basename "$formula" .rb)" || failed_count=$((failed_count + 1))
    done
  fi
  if [ "$failed_count" -gt 0 ]; then
    afdata_error formula_test_failed "Formula checks failed; see the log events above" \
      --field failed_count --json="$failed_count"
  fi
}

# brew_step NAME COMMAND... : run one brew command, and report it if it fails.
brew_step() {
  local name="$1" status=0
  shift
  brew "$@" >&2 || status=$?
  [ "$status" -ne 0 ] || return 0
  afdata_log error "A brew command failed" --field formula --text="$name" \
    --field command --text="brew $1" --field exit_code --json="$status"
  return 1
}

install_formula() {
  local name="$1" status=0
  if brew list --formula "$name" >/dev/null 2>&1; then
    afdata_log error "Refusing to alter an already-installed formula" --field formula --text="$name"
    return 1
  fi
  brew_step "$name" install --formula "$TAP/$name" || return 1
  brew_step "$name" test "$TAP/$name" || status=1
  brew_step "$name" audit --strict "$TAP/$name" || status=1
  # Always clean up a package this test installed, including after a failed
  # functional check; the preflight above ensures it never removes user state.
  brew_step "$name" uninstall --formula "$TAP/$name" || status=1
  return "$status"
}

case "$MODE" in
  static) run_static ;;
  install) run_install ;;
  all) run_static; run_install ;;
esac

report="$(afdata_cli object --raw --field message --text="Tap checks passed" --field mode --text="$MODE")"
afdata_result --json "$report"
