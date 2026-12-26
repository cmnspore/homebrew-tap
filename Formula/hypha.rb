class Hypha < Formula
  desc "The reference CMN client CLI — release spores, query synapses, resolve bonds, and manage your local mycelium."
  homepage "https://github.com/cmnspore/cmn-hypha"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.6.1/hypha-v0.6.1-aarch64-apple-darwin.tar.gz"
      sha256 "b54d8b5c40c77f71e0d677950a8c2b9cc347ce9e990f20ef2f4aee17233cbc80"
    end
    on_intel do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.6.1/hypha-v0.6.1-x86_64-apple-darwin.tar.gz"
      sha256 "612eed4387ba4f75795c65c1986427f1a6c13433bdb2cf19c5668d6fb159b4cf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.6.1/hypha-v0.6.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "97aa82b33af6773a8590b017fb167f68ce6f966f28af89e5a6fbe9bd76fdb6be"
    end
    on_intel do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.6.1/hypha-v0.6.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "75a9e0c2a93bd3282ab8415e4bfe39ade025eb5645117409718444452794c0c3"
    end
  end

  def install
    bin.install "hypha"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hypha --version")
  end
end
