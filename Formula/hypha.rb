class Hypha < Formula
  desc "The reference CMN client CLI — release spores, query synapses, resolve bonds, and manage your local mycelium."
  homepage "https://github.com/cmnspore/cmn-hypha"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.5.2/hypha-v0.5.2-aarch64-apple-darwin.tar.gz"
      sha256 "fd3ce2efd0feeca12fc1c15091fab94bbde62a947b19845f15887a3d070f201f"
    end
    on_intel do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.5.2/hypha-v0.5.2-x86_64-apple-darwin.tar.gz"
      sha256 "22257eed0fc72bc2fca2d4ae27a6eb2503ce9e1584890eb921569ca0ff178872"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/cmnspore/cmn-hypha/releases/download/v0.5.2/hypha-v0.5.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "798e3026471a8a4a4021bd062fa81dbc4c80897a1e23ea6ed579c0154298367d"
    end
  end

  def install
    bin.install "hypha"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hypha --version")
  end
end
