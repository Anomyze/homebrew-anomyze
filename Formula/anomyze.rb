# Homebrew formula for the Anomyze daemon.
#
# Tap:     brew tap Anomyze/anomyze
# Install: brew install anomyze
#
# After install, register the NMH manifest for your Chrome extension:
#   anomyze --install-nmh --extension-id=YOUR_32_CHAR_ID
# Then fully quit and relaunch Chrome.
#
# THIS FILE IS THE TEMPLATE for scripts/ops/release-homebrew.sh. At release
# time the script sets `version`, points every `url` at the immutable
# releases/daemon/vX.Y.Z/ directory, fills each `sha256` from that release's
# SHA256SUMS, writes the result back here and stages it in the tap for the
# owner to push. Edit everything else (desc, install, caveats) by hand.
# Until a versioned release has been rendered, the sha256 values below are
# placeholders: brew refuses to install on the checksum mismatch.
#
# Binary renamed from `anomyzed` → `anomyze` in 0.6.1. A backwards-compat
# `anomyzed` symlink is installed alongside the new binary for one release
# line so existing scripts that call `anomyzed` keep working.

class Anomyze < Formula
  desc "Anomyze P2P daemon — encrypted mesh network for Chrome"
  homepage "https://anomyze.com"
  version "0.20.43"
  license "Proprietary"

  on_macos do
    on_arm do
      url "https://download.anomyze.network/releases/daemon/v0.20.43/anomyze-darwin-arm64"
      sha256 "c27322273b4c9acc8b78bd9d47c6fa9fb1cf2327970c7627917e41b024e50ece"
    end

    on_intel do
      url "https://download.anomyze.network/releases/daemon/v0.20.43/anomyze-darwin-amd64"
      sha256 "74d146988290d8c9b3d1c73833af78dfd995072b57dd58ea2cbb0cdd17428981"
    end
  end

  on_linux do
    on_arm do
      url "https://download.anomyze.network/releases/daemon/v0.20.43/anomyze-linux-arm64"
      sha256 "dbf1cd6de2806c702e69d6c180eb1e424468867bac7fd07dc8440478bafe3be1"
    end

    on_intel do
      url "https://download.anomyze.network/releases/daemon/v0.20.43/anomyze-linux-amd64"
      sha256 "8283b32366b0b16d1a2863454f29ea7d475ceeca088ecfadcfd364d82ebf4c72"
    end
  end

  def install
    # The downloaded file has the full architecture-specific name.
    # Rename it to `anomyze` on install.
    bin.install Dir["anomyze-*"].first => "anomyze"
    # Backwards-compat symlink — one release line.
    bin.install_symlink "anomyze" => "anomyzed"
  end

  # `brew services start anomyze` runs the daemon at login (a launchd agent on
  # macOS, a systemd user unit on Linux), so the machine is a node without
  # Chrome open. --service: no native messaging on stdin, the identity in
  # ~/.anomyze, IPC + console on loopback only, one daemon per data dir;
  # Chrome's native-messaging host attaches to it instead of starting another.
  service do
    run [opt_bin/"anomyze", "--service"]
    keep_alive true
    log_path var/"log/anomyze.log"
    error_log_path var/"log/anomyze.log"
  end

  def caveats
    <<~EOS
      ◉ Anomyze — your private node

        Start it now and at every login:   brew services start anomyze
        Next: open app.anomyze.com and sign in — this computer will appear in Nodes.

      Optional
        Menu-bar app (macOS; updates itself, brew never touches it). Checked against the signed release
        before it is opened (needs `brew install minisign`):
          d="$(mktemp -d)" && cd "$d" && u=https://download.anomyze.network/releases/daemon/v#{version} && \\
            curl -fsSLO "$u/AnomyzeMenuBar.zip" -O "$u/SHA256SUMS" -O "$u/SHA256SUMS.minisig" && \\
            minisign -Vm SHA256SUMS -P RWRb0d4I7vkkbmf44H64ZLYVOTVG8Mt7oJJXmFhgJZ+pcfCqAcBsJN2T && \\
            grep ' AnomyzeMenuBar.zip$' SHA256SUMS | shasum -a 256 -c - && ditto -x -k AnomyzeMenuBar.zip app && \\
            mkdir -p ~/Applications && ditto app/AnomyzeMenuBar.app ~/Applications/Anomyze.app && open ~/Applications/Anomyze.app
        Direct browser link (one keychain prompt):  anomyze --install-trust
        Chrome extension:  anomyze --install-nmh --extension-id=<32-char id>, then quit and reopen Chrome

      Log: #{var}/log/anomyze.log · console: anomyze console
      Before `brew uninstall anomyze`: anomyze --uninstall-nmh; anomyze --uninstall-trust
    EOS
  end

  test do
    assert_match "anomyze", shell_output("#{bin}/anomyze --version")
  end
end
