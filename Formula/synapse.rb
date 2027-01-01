class Synapse < Formula
  desc "The reference CMN indexer — ingests signed manifests, indexes spores and myceliums, serves discovery queries, and syncs across instances via Nostr."
  homepage "https://github.com/cmnspore/cmn-synapse"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.5.0/synapse-v0.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "096cca940953c79436c9a17c8176cc2ede59daa5bf30e18679ebcbad99198c18"
    end
    on_intel do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.5.0/synapse-v0.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "308c4ca2e2e7d8dec09946b58e81ed97289ffc8b654786b13f2f13b4c254ba4c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.5.0/synapse-v0.5.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "02a78f231baf2e08e449e0027a3f13b362e80df8526723acaf4c4515491a3656"
    end
    on_intel do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.5.0/synapse-v0.5.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "d55197a8b8145bf6d15bc7c59a389d6bbc409da7e4c511de91c12fae7f3fe0c8"
    end
  end

  def install
    bin.install "synapse"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/synapse --version")
  end
end
