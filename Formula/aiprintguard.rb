# typed: false
# frozen_string_literal: true

# brew tap sarhej/tap && brew install aiprintguard
class Aiprintguard < Formula
  desc "Local macOS guard against AI app device fingerprinting"
  homepage "https://github.com/sarhej/aiprintguard"
  license "MIT"
  version "1.0.1"

  on_macos do
    on_arm do
      url "https://github.com/sarhej/aiprintguard/releases/download/v1.0.1/aiprintguard-macos-arm64.tar.gz"
      sha256 "7dce55db640733e2ba5308749dcf1712717110323eed5e7235f23ebd9d2e53d1"
    end
    on_intel do
      odie "AIPrintGuard Homebrew bottles are arm64-only for now. Install from git: brew install --HEAD sarhej/tap/aiprintguard-source"
    end
  end

  depends_on :macos

  def install
    libexec.install "aiprintguard-cli"
    libexec.install "AIPrintGuard_AIPrintGuardEngine.bundle"
    chmod 0755, libexec/"aiprintguard-cli"
    bin.install_symlink libexec/"aiprintguard-cli" => "aiprintguard-cli"
    prefix.install "AIPrintGuard.app"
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