# Formula/changesette.rb in iorate/homebrew-tap is generated from
# packaging/changesette.rb in iorate/changesette by the release workflow there,
# which fills in the version and the checksums. Edit packaging/changesette.rb,
# not the copy in the tap.
class Changesette < Formula
  desc "Version and changelog manager using the changesets file format"
  homepage "https://github.com/iorate/changesette"
  version "@VERSION@"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/iorate/changesette/releases/download/v@VERSION@/changesette-v@VERSION@-aarch64-apple-darwin.tar.gz"
      sha256 "@MACOS_ARM64_SHA256@"
    end
    on_intel do
      url "https://github.com/iorate/changesette/releases/download/v@VERSION@/changesette-v@VERSION@-x86_64-apple-darwin.tar.gz"
      sha256 "@MACOS_X64_SHA256@"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/iorate/changesette/releases/download/v@VERSION@/changesette-v@VERSION@-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "@LINUX_ARM64_SHA256@"
    end
    on_intel do
      url "https://github.com/iorate/changesette/releases/download/v@VERSION@/changesette-v@VERSION@-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "@LINUX_X64_SHA256@"
    end
  end

  def install
    bin.install "changesette"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/changesette --version")
  end
end
