# typed: false
# frozen_string_literal: true

class Aiprintguard < Formula
  desc "Local macOS guard against AI app device fingerprinting"
  homepage "https://github.com/sarhej/aiprintguard"
  url "https://github.com/sarhej/aiprintguard/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "001f36d1a5f59310a8704d199a5b513a543b6dc8f8b0fe71e7d9035f6531ed08"
  license "MIT"
  head "https://github.com/sarhej/aiprintguard.git", branch: "main"

  depends_on :macos
  depends_on xcode: ["15.0", :build]

  def install
    # SwiftPM needs a writable HOME and caches inside the build tree (Homebrew sandbox).
    with_env(
      "HOME" => buildpath.to_s,
      "XDG_CACHE_HOME" => (buildpath/"cache").to_s,
      "CLANG_MODULE_CACHE_PATH" => (buildpath/"clang-module-cache").to_s,
      "SWIFT_PACKAGE_CACHE_PATH" => (buildpath/".swiftpm-cache").to_s
    ) do
      system "./Scripts/build-app.sh"
    end

    libexec.install "dist/aiprintguard-cli"
    libexec.install "dist/AIPrintGuard_AIPrintGuardEngine.bundle"
    chmod 0755, libexec/"aiprintguard-cli"

    bin.install_symlink libexec/"aiprintguard-cli" => "aiprintguard-cli"
    prefix.install "dist/AIPrintGuard.app"
    bin.install_symlink prefix/"AIPrintGuard.app/Contents/MacOS/AIPrintGuard" => "aiprintguard"
  end

  def caveats
    <<~EOS
      Menu bar app installed at:
        #{prefix}/AIPrintGuard.app

      Launch with `aiprintguard` or drag the app into /Applications.
      Scan from Terminal: `aiprintguard-cli scan`
    EOS
  end

  test do
    output = shell_output("#{bin}/aiprintguard-cli scan --json")
    json = JSON.parse(output)
    assert json.key?("findings")
    assert_predicate prefix/"AIPrintGuard.app/Contents/MacOS/AIPrintGuard", :exist?
  end
end