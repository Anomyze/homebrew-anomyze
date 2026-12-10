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
  version "0.20.18"
  license "Proprietary"

  on_macos do
    on_arm do
      url "https://download.anomyze.network/releases/daemon/v0.20.18/anomyze-darwin-arm64"
      sha256 "c6f5026307cd1b790950634f0165516668ae41521557354236201b8787dd8b51"
    end

    on_intel do
      url "https://download.anomyze.network/releases/daemon/v0.20.18/anomyze-darwin-amd64"
      sha256 "0a3338c65862d3a4e8da759e660000c1ab1db4ba46df3c1f46a5524715d58597"
    end
  end

  on_linux do
    on_arm do
      url "https://download.anomyze.network/releases/daemon/v0.20.18/anomyze-linux-arm64"
      sha256 "5ac07e34735d2799ce5711ac3c189648870f1ba4bb87bac5634a1c1ee245805e"
    end

    on_intel do
      url "https://download.anomyze.network/releases/daemon/v0.20.18/anomyze-linux-amd64"
      sha256 "f06a65a0fcd1cb33c3c6dff841c650044ada19e3f1ddef7d57e8fd447f4a00a6"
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
        Menu-bar app (macOS; updates itself, brew never touches it):
          curl -fsSLo /tmp/Anomyze.zip https://download.anomyze.network/releases/daemon/v#{version}/AnomyzeMenuBar.zip
          ditto -x -k /tmp/Anomyze.zip /tmp/anomyze-app && mkdir -p ~/Applications && \\
            ditto /tmp/anomyze-app/AnomyzeMenuBar.app ~/Applications/Anomyze.app && open ~/Applications/Anomyze.app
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
