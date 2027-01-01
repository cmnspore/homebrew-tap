class Hypha < Formula
  desc "The reference client for the Content Mycelial Network (CMN): find, review, and take spores, and publish your own from your own domain."
  homepage "https://github.com/cmnspore/cmn-hypha"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.7.0/hypha-v0.7.0-aarch64-apple-darwin.tar.gz"
      sha256 "47e97e8e712393ea53092ccc805977ec8fb0e2c46b85a0d4c25cd9c39f7bf94d"
    end
    on_intel do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.7.0/hypha-v0.7.0-x86_64-apple-darwin.tar.gz"
      sha256 "8b090169e0b98e146db89c41bd4a2dc4ab71b8b683a3c9fde3803c04f97ad225"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.7.0/hypha-v0.7.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "bb7a23336288a5cde46f71fd73580b4f6a5c92ff2315451601aa1e52326f807a"
    end
    on_intel do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.7.0/hypha-v0.7.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "d8fba5c0506ba6f101b0e24fd419eff8b9c578f12fbb941a190f06242c25b95d"
    end
  end

  def install
    bin.install "hypha"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hypha --version")
  end
end
