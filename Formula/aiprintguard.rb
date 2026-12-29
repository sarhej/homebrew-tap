# typed: false
# frozen_string_literal: true

class Aiprintguard < Formula
  desc "Local macOS guard against AI app device fingerprinting"
  homepage "https://github.com/sarhej/aiprintguard"
  url "https://github.com/sarhej/aiprintguard/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "c2bcbc243675a7cb9f78230b5b4ed64b31bd410303000ac988f4e56d129697ec"
  license "MIT"
  head "https://github.com/sarhej/aiprintguard.git", branch: "main"

  depends_on :macos
  depends_on xcode: ["15.0", :build]

  def install
    brew_env = {
      "HOME" => buildpath.to_s,
      "XDG_CACHE_HOME" => (buildpath/"cache").to_s,
      "CLANG_MODULE_CACHE_PATH" => (buildpath/"clang-module-cache").to_s,
      "SWIFT_PACKAGE_CACHE_PATH" => (buildpath/".swiftpm-cache").to_s
    }
    (buildpath/"cache").mkpath
    system brew_env, "/bin/zsh", "./Scripts/build-app.sh"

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