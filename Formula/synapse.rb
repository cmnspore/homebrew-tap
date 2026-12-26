class Synapse < Formula
  desc "The reference CMN indexer — ingests signed manifests, indexes spores and myceliums, serves discovery queries, and syncs across instances via Nostr."
  homepage "https://github.com/cmnspore/cmn-synapse"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.4.0/synapse-v0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "6e9e0bc6a43a29ab967bb56c8bca0ff1de1ed8e3f382eb62fc4d4fe0d620abf8"
    end
    on_intel do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.4.0/synapse-v0.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "83c392e7779d8fa08c6b671554a17a4218a6516e33b15603c7bfec6919d3e5a7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.4.0/synapse-v0.4.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "db582af1367f4983ed1bd919cb70430c20770d1c82f68105f6c40e65ed6a8727"
    end
    on_intel do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.4.0/synapse-v0.4.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "115d4ae6989e43f251bfec7a2a26a0f801420a23666b5f9172336ba7b13ffef4"
    end
  end

  def install
    bin.install "synapse"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/synapse --version")
  end
end
