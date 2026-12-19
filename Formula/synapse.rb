class Synapse < Formula
  desc "The reference CMN indexer — ingests signed manifests, indexes spores and myceliums, serves discovery queries, and syncs across instances via Nostr."
  homepage "https://github.com/cmnspore/cmn-synapse"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.3.2/synapse-v0.3.2-aarch64-apple-darwin.tar.gz"
      sha256 "2304eb401fa06e5a4b0f4d6ee724b618373dcb8ebfcbbba3210d8408df686a4e"
    end
    on_intel do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.3.2/synapse-v0.3.2-x86_64-apple-darwin.tar.gz"
      sha256 "a9c2b82d5818f46990274d930b17f4733c7385b879df453fbee321272d7d3ce3"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/cmnspore/cmn-synapse/releases/download/v0.3.2/synapse-v0.3.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "5fd5a179afc91f0b002b1eca5d09ac84e385b372355f42b7514563f93a3a1374"
    end
  end

  def install
    bin.install "synapse"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/synapse --version")
  end
end
