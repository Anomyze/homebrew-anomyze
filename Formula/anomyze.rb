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
  version "0.20.10"
  license "Proprietary"

  on_macos do
    on_arm do
      url "https://download.anomyze.network/releases/daemon/v0.20.10/anomyze-darwin-arm64"
      sha256 "8e9e4433c243834709e2c5b28e8f50693fba1b7f9b3b8209330ddc9205d132d5"
    end

    on_intel do
      url "https://download.anomyze.network/releases/daemon/v0.20.10/anomyze-darwin-amd64"
      sha256 "8139c78bec923cdebf3a89b1bcd8721ad1142dd7de5ecc0c73ce30e2c795173c"
    end
  end

  on_linux do
    on_arm do
      url "https://download.anomyze.network/releases/daemon/v0.20.10/anomyze-linux-arm64"
      sha256 "06e8315dc15df8e132d756eeeb883c2e7fb109f0be4353b1429654ac258f2f2b"
    end

    on_intel do
      url "https://download.anomyze.network/releases/daemon/v0.20.10/anomyze-linux-amd64"
      sha256 "a74b5c2be8fc0c2e162939d803f0246eb467c1a38780da014139bf539a04845f"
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
      Start the daemon now and at every login (it shows up as a node without
      Chrome open):

        brew services start anomyze

      To complete setup, register the NMH manifest for your Chrome extension:

        anomyze --install-nmh --extension-id=YOUR_32_CHAR_ID

      Your Extension ID is visible at chrome://extensions with Developer Mode on.
      Then FULLY QUIT Chrome (⌘Q on Mac) and relaunch.

      To use the daemon path from the webapp (anomyze.network), trust the
      daemon's local CA — wss://localhost only works once it's in your keychain:

        anomyze --install-trust

      Run it as yourself, not with sudo. It creates ~/.anomyze/certs/wss-ca.pem
      if missing (a CA limited to localhost, 127.0.0.0/8 and ::1 whose signing
      key is never stored) and adds it to your login keychain. Upgrading from
      an older release: run it again — it replaces the old, unrestricted CA.

      To run the daemon at login, without Chrome open:

        brew services start anomyze

      Chrome's extension then attaches to it. Log: #{var}/log/anomyze.log.
      Check it with: anomyze console

      The menu-bar app (the globe in the menu bar, and the first-run window
      that connects this computer to your account) is not part of this
      formula yet (a cask is a follow-up). On macOS, get it from this release:

        curl -fsSLo /tmp/AnomyzeMenuBar.zip \
          https://download.anomyze.network/releases/daemon/v#{version}/AnomyzeMenuBar.zip
        mkdir -p ~/Applications && ditto -x -k /tmp/AnomyzeMenuBar.zip /tmp/anomyze-menu && \
          ditto /tmp/anomyze-menu/AnomyzeMenuBar.app ~/Applications/Anomyze.app
        open ~/Applications/Anomyze.app

      Its SHA-256 is in that release's SHA256SUMS. It is not signed by Apple
      yet: if macOS refuses it, right-click it in Finder → Open → Open (once).

      Updates: `brew upgrade anomyze` updates the daemon only. Once the app is
      in ~/Applications/Anomyze.app it updates itself from the signed release
      (Check for updates in its menu, or automatically) — brew never touches it.

      The legacy `anomyzed` command is a symlink to `anomyze` for this release.
      New scripts should call `anomyze` directly.

      To uninstall the NMH manifest + CA trust before removing this formula
      (and `brew services stop anomyze` if you started it):
        anomyze --uninstall-nmh
        anomyze --uninstall-trust
    EOS
  end

  test do
    assert_match "anomyze", shell_output("#{bin}/anomyze --version")
  end
end
