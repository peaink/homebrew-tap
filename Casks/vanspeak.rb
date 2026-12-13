# Rendered by release/channels.ts from packaging/templates/homebrew/Casks/cask.rb.
# Lives in peaink/homebrew-tap (Casks/vanspeak.rb). Users: brew install --cask peaink/tap/vanspeak
#
# Phase 1 (free): the app is signed with VanSpeak's own stable self-signed identity, not a Developer ID, so it is
# not notarised. Homebrew quarantines the download and Gatekeeper blocks the first launch; the person allows it once
# in System Settings > Privacy & Security > Open Anyway. The quarantine is kept on purpose (no xattr stripping).
# Homebrew carries that approval to later upgrades while the new app satisfies the old one's designated requirement
# (cask/upgrade.rb, inherit_user_approval!), and macOS keeps the Microphone, Accessibility and Automation grants for
# the same reason (TN3127): one certificate, one identifier, forever (inkwire/packaging/mac/signing.toml).
#
# The app registers its own background agent (SMAppService, Contents/Library/LaunchAgents) the first time it
# is opened. Upgrades come from `brew upgrade` (auto_updates false). No install steps: Homebrew 7 runs them inside
# its sandbox, where `open` cannot reach LaunchServices, and writes the carried approval only after them, so a
# postflight could never start the new app (item 132, 2026-12-12). The running agent watches its own bundle instead:
# once the new one is in place and approved, it asks the new app to hand over to its agent, make before break
# (crates/mac/src/mac/app_bundle.rs, watch_bundle). Executing the app from brew would also show Gatekeeper's
# dialog mid-install on a fresh install (rehearsal, 2026-12-01).
# No `quit:` or `login_item:` directive: both send Apple events, which would ask the person running brew for
# Automation consent. No `launchctl:` directive either: Homebrew runs it on every upgrade too, which would remove
# the agent until the next login. After an uninstall the agent notices its app is gone and boots itself out of
# launchd within two minutes (crates/mac/src/mac/app_bundle.rs, bundle_tick).
cask "vanspeak" do
  version "6.13.10"
  sha256 "9fc7ccd86b81c3104c48bc4532539a01eda3db33fd5fd718e4287981d9241d43"

  url "https://github.com/peaink/peaink/releases/download/v#{version}/vanspeak-#{version}-macos-arm64.zip"
  name "VanSpeak"
  desc "Dictation for every app: speak, and the text is typed where you are writing"
  homepage "https://github.com/peaink/peaink"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates false
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "VanSpeak.app"

  zap trash: [
    "~/Library/Application Support/dictation",
    "~/Library/Caches/com.vanjobber.dictation",
    "~/Library/Logs/dictation.log",
    "~/Library/Preferences/com.vanjobber.dictation.plist",
  ]

  caveats <<~EOS
    VanSpeak is signed by its makers but not notarised by Apple yet, so macOS asks once.
    Open VanSpeak from Applications; when macOS says it cannot verify it, open
    System Settings > Privacy & Security, click Open Anyway next to VanSpeak, and confirm.
    VanSpeak then asks for Microphone, Accessibility and Automation, and starts at every login.
    Later upgrades keep that approval and those permissions.
  EOS
end
