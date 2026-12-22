<p align="center">
  <img src="App/Resources/Assets.xcassets/AppIconDrive.appiconset/icon.png" width="128" alt="Unraid Drive">
</p>

# Unraid Drive

**Your Unraid shares in the Files app on iPhone, iPad and Apple Vision Pro, and in the Finder on the Mac — at home or on 5G, no VPN.**

Unraid Drive is a native SwiftUI app with a **File Provider extension**: your Unraid shares appear in the Files app next to iCloud Drive, so every app that can open the Files picker can read and write files on your NAS. A small read-only dashboard shows the array, shares, the gateway container and notifications.

It talks to [`unraid-gateway`](https://github.com/sidimam/unraid-gateway), a 10 MB container running on Unraid that authenticates with your **Unraid API key**, serves the shares you choose, and proxies the Unraid GraphQL API.

📖 **Setup guide, step by step: the [Wiki](https://github.com/sidimam/unraid-drive/wiki).**

## Download

[![App Store](https://img.shields.io/badge/App%20Store-iPhone%20%C2%B7%20iPad%20%C2%B7%20Vision%20Pro%20%C2%B7%20Mac-0D96F6?logo=apple&logoColor=white)](https://apps.apple.com/app/id6809862123)
[![Latest release](https://img.shields.io/github/v/release/sidimam/unraid-drive?label=Mac%20DMG&color=FF8C2F&logo=apple&logoColor=white)](https://github.com/sidimam/unraid-drive/releases/latest/download/Unraid-Drive-macOS.dmg)
[![Homebrew](https://img.shields.io/badge/Homebrew-brew%20install%20--cask%20sidimam%2Ftap%2Funraid--drive-FBB040?logo=homebrew&logoColor=black)](https://github.com/sidimam/homebrew-tap)
[![Changelog](https://img.shields.io/badge/What's%20new-CHANGELOG-lightgrey)](changelog.md)

- **App Store** (universal purchase): iPhone, iPad, Apple Vision Pro and Mac — version 1.1 in review, 1.0 live on visionOS.
- **Mac DMG**: Developer ID signed and notarized, from the [latest GitHub release](https://github.com/sidimam/unraid-drive/releases/latest).
- **Homebrew**: `brew install --cask sidimam/tap/unraid-drive`, update with `brew upgrade --cask unraid-drive`.
- **Server**: [unraid-gateway](https://github.com/sidimam/unraid-gateway) container (Community Applications) or `brew install sidimam/tap/unraid-gateway`.

| | | |
|---|---|---|
| ![](Screenshots/iphone-6.9/05-files-app.png) | ![](Screenshots/iphone-6.9/03-dashboard.png) | ![](Screenshots/iphone-6.9/06-add-server.png) |

## Features

- **Files app integration** through `NSFileProviderReplicatedExtension`: browse, open, save, move, rename, delete; on-demand download; resumable chunked uploads; background change detection via the gateway change feed.
- **Works anywhere**: publish the gateway with Cloudflare Tunnel (no port forwarding, works behind CGNAT) or any reverse proxy with a valid certificate.
- **Two connection modes**: direct HTTPS, or **Cloudflare Access** with a service token (`CF-Access-Client-Id` / `CF-Access-Client-Secret`), like Unraid Deck. Both fields accept the lines exactly as copied from the Cloudflare dashboard.
- **Per-user access**: add your Unraid username and password and the gateway applies your SMB share permissions (public / secure / private, read and write lists), verified by Unraid's Samba. Read-only shares are read-only in the Files app too.
- **Dashboard** fed by the Unraid API: system info, CPU/memory load, notifications, array state and usage, parity check, disk temperatures, share usage, and the unraid-gateway container with its update badge (other containers stay in the Unraid web UI).
- **Demo mode**: a built-in sample server that works offline, in the app and in the Files app. Handy for App Store review and for trying the app before installing the container.
- **7 languages**: English, Italian, Spanish, French, German, Simplified Chinese and Arabic (right-to-left). The app follows the device language; Settings has a language picker with a "System" option, plus a System/Light/Dark theme switch.
- **Unraid look**: accent, headers and titles in the Unraid orange (#FF8C2F); the app icon (the Unraid bars feeding a network drive, artwork in `Design/`, distinct from the gateway icon) comes in six colours with light, dark and tinted variants; the chosen **App colour** also tints titles, headers, toggles and the Mac menu bar panel. `scripts/make_icons.py` derives them from the artwork, including the Icon Composer documents in `App/Icons` (Liquid Glass: translucent glass layers for iOS 26+ and macOS 26+; the PNG icon sets remain for older systems).
- **Sync like the big ones** (gateway 0.5+): items are addressed by the gateway's stable ids and the extension asks the gateway's change journal "what changed since sequence N" instead of walking the shares, so renames, moves and deletions made from anywhere (SMB, other containers, the app) reach the Files app within minutes and identities survive reinstalls. Older gateways still work through the legacy feed.
- **Home Screen quick actions**: long-press the icon for Open the Files app, Test connection, Add server.
- **Shortcuts and Siri** (App Intents, iPhone/iPad/Vision Pro/Mac): *Save clipboard to Unraid Drive* (text → .txt, image → .png, file as is), *Upload file*, *Get file* (returns the file to the next action), *List folder*, *Refresh Unraid Drive locations*, *Test connection*. Phrases in the 7 languages; the actions also appear in Spotlight.
- **Notifications**: the app tells you when a gateway stops answering (and when it is back) and when the Files app / Finder could not upload or download a file (from the extension's activity log). No in-app switches: a *Notifications ›* row opens the system settings.
- **Walkthrough at every update**: features and what's new, iCloud step (restore the configuration found in iCloud, or turn sync on — one backup shared by iPhone, iPad, Vision Pro and Mac), notification permission. Every step can be skipped; iCloud stays available in Settings.
- **Background refresh**: the app wakes its Files locations about once an hour, so a gateway restart (update, nightly backup) does not leave them paused until the next launch.
- **Walkthrough** on first launch, re-openable with **?**.
- **Self-contained profiles** (1.5.3): URL, mode, shares and credentials (API key, Cloudflare service token, Unraid user/password) are one profile, shared with the app's own extensions through the app group. No analytics, no third-party servers.
- **iCloud sync** (Settings, on by default): the profiles, credentials included, are saved **encrypted** in iCloud Drive › Unraid Drive › `configuration.unraiddrive` (AES-GCM; the configuration password is kept in iCloud Keychain, end-to-end encrypted), so a new or reinstalled iPhone, iPad, Mac, Vision Pro or Apple TV gets them complete and registers itself on each gateway. On the device the credentials stay in the Keychain. A restore page appears when iCloud holds a configuration and the device has none.
- **Connection test** with five checks (reachability, key, shares, write probe, Files location) and **edit server** without losing the Files app location.
- **Choose which shares to show** (1.2): after connecting, in the walkthrough, from Settings › Shares to show or in the server's details, tick the shares you want in Files, the Finder, Shortcuts and on Apple TV. The gateway already limits the list to what your Unraid user may see; this filter is yours, like the folder selection of Google Drive/OneDrive, and travels with the iCloud configuration.
- **File explorer in the app** (1.3): Files-style browser on every device — list/icons, sort, search, Info, new folder, upload, rename, move, copy, share, download, delete, multi-selection with batch actions — with Quick Look and built-in viewers (mpv for MKV/AVI/WebM/FLAC…, EPUB, CBZ, ZIP; text and PDF on Apple TV).
- **Device registration** (1.3, gateway 0.9+): every installation is registered on the gateway and can be revoked there (web UI › Devices); the app then asks to sign in again. After a reinstall on the same hardware the app comes back as the same device (id remembered in iCloud); otherwise the gateway (0.9.1+) marks the previous entry as *old*.
- **Universal**: iPhone, iPad, native visionOS, macOS and Apple TV from one codebase.
- **Adaptive layout** (1.5.4): two columns (shares + folders) on iPad, Vision Pro and the open iPhone Duo; on the iPhone Duo half open, the folders above the fold and a control deck (profile, path, shares) below; the folder you are in follows every change of layout.
- **Apple TV**: media browser through the gateway with the user's own permissions — Apple formats with the system player, everything else (MKV, AVI, WebM, FLAC, …) with a built-in mpv player (libmpv + FFmpeg, LGPL, via [MPVKit](https://github.com/mpvkit/MPVKit); needs unraid-gateway 0.6+ for its media tickets), dashboard; pairing by an 8-character code from iPhone/iPad/Mac (credentials travel AES-GCM encrypted through iCloud Key-Value Storage). See [Step 8](https://github.com/sidimam/unraid-drive/wiki/Step-8-Unraid-Drive-on-Apple-TV).
- **On the Mac, like the big cloud drives**: every server is a location in the Finder sidebar (`~/Library/CloudStorage/UnraidDrive-<server>`, files download on demand, the Finder shows the sync badges), with a menu bar panel laid out like the system's menu bar extras — the health dot with a one-line status (click: the full Status page), a large tile per server that opens it in the Finder, a card only when something needs attention, pause/resume, and a gear menu with Settings (⌘,), Activity (every download, upload, rename and deletion, with an Errors filter), Offline files (space used locally, free it up), About, Launch at login and Quit. The window has a Finder-style sidebar (Overview and shares) and Settings is its own window. The location must be enabled once in System Settings › General › Login Items & Extensions › File Providers; the app shows a banner until it is.

## Install on the Mac

- **Mac App Store** (universal purchase with the iOS app) — when the review is done.
- **Homebrew**: `brew install --cask sidimam/tap/unraid-drive` (installs the same Developer ID signed, notarized DMG from the GitHub Releases into `/Applications`; update with `brew upgrade --cask unraid-drive`).
- **DMG**: download `Unraid-Drive-<version>.dmg` from the [Releases](https://github.com/sidimam/unraid-drive/releases/latest), drag *Unraid Drive* into Applications. Apple Silicon or Intel, macOS 14+.

After the first launch enable the extension under System Settings › General › Login Items & Extensions › File Providers ([Step 7 of the wiki](https://github.com/sidimam/unraid-drive/wiki/Step-7-Unraid-Drive-on-the-Mac)). `scripts/make_dmg.sh` builds, notarizes and staples the DMG.

## What's new

**1.5.9 (build 55):** on the Mac, Settings › Help and what's new opens the walkthrough again (on the main window, which comes back if it was closed).

**1.5.9 (build 54):** the Mac app feels native — a Finder-style sidebar with the server's Overview and its shares; Settings in its own window (⌘,); the Overview laid out like System Settings, with the actions in the toolbar and the shares folded; a cleaner menu bar panel: the health dot with one line, a large *Open in Finder* tile, a card only when something needs you, the activity in its own window. On every device the health dot shows one line and opens a full **Status** page with every check.

**1.5.8 (build 53):** Settings laid out like the system Settings — on iPhone a list of topics, each opening its own page; on iPad (full screen), Vision Pro, Mac and the open iPhone Duo two columns, topics on the left and the page on the right; the explanations sit behind an (i) on each page.

**1.5.7 (build 52):** System information shows the memory really in use — total minus available, as on the Unraid dashboard (it used to count the file cache and the ZFS ARC and looked almost full); the dashboard's CPU, memory, array and share labels are translated instead of always English.

**1.5.6 (build 51):** security release (audit of December 2026) — the configuration synced through iCloud is encrypted (`configuration.unraiddrive` in iCloud Drive; its password in iCloud Keychain, shown in Settings › iCloud › Configuration password for an Apple TV or a device without iCloud Keychain); no credentials in clear in iCloud key-value storage or in the app group any more (they move to the Keychain at the first launch); Apple TV pairing with an 8-character code and a stronger key derivation; the Shortcuts actions that read or write files need the device unlocked; a warning for plain http gateway URLs.

**1.5.5 (build 50):** the Files app and the Finder no longer look for a trash in Unraid Drive locations (the NAS has none — deletions are final), which silences a recurring error in the system log; the Mac app outside the App Store (DMG, Homebrew) is signed with Apple's new Developer ID G2 certificate authority.

**1.5.4 (build 49):** two columns on iPad, Vision Pro and the open iPhone Duo (shares in the sidebar, folders on the right); the iPhone Duo half open becomes a small laptop — folders above the fold, a control deck below; the current folder survives opening, closing and folding.

**1.5.3 (build 48):** the iCloud configuration survives a reinstall from scratch — the API key, the Cloudflare service token and the Unraid login are now part of the profile and sync with it (before, they depended on iCloud Keychain and often did not arrive: "API key and Cloudflare headers missing" on a new iPhone). Existing Keychain items are moved into the profiles at the first launch; Apple TV can take the configuration straight from iCloud.

**1.5.2 (build 47):** urgent fix — on iPhone and iPad the Files location showed "Content unavailable": the extension's item index grew past iOS's 20 MB limit for Files extensions; it is now a small bounded cache, an oversized one is discarded at launch, and *Rebuild the Files location* is in the profile page.

**1.5.1 (build 46):** sync conflicts between your own devices solved with a quick content fingerprint (same bytes → nothing moves, no conflict), the *This device wins* rule (also for Downloads sync), the File Provider stops re-signing-in at every item and caches its session in the Keychain. Needs unraid-gateway 0.16 for the fingerprint (older gateways: old behaviour).

**1.5 (build 45):** folder sync on the Mac and Photos backup on every device (plus Downloads sync on iPhone/iPad/Vision Pro), registered on the gateway and pausable from its web UI; the *Save to Unraid Drive* share extension; Handoff and "open where I left off"; the Finder shows new NAS files within seconds.

**1.4.2 (build 44):** the health dot concerns only Unraid Drive and its gateway (gateway checks, credentials, Files/Finder location, failed transfers, device registration), each reason listed with its fix; Mac menu bar panel aligned; selection circles on the Mac; no walkthrough when a profile exists; New folder and Recent destinations in the move/copy picker.

**1.4.1 (build 43):** System information shows the real installed memory; Unraid's own notifications are left to Unraid (no longer in the health dot nor in the dashboard).

**1.4 (build 42):** the app opens on your folders; one Settings screen with a Profiles section (servers, connections, credentials); a health dot (green / yellow / red) next to the title that opens the dashboard; System information; the same on Apple TV and the Mac.

**1.3.2 (build 41):** Liquid Glass app icon (Icon Composer documents in `App/Icons`, translucent glass layers, coloured alternates included) and toolbar items with title + symbol for iPhone Duo's vertical bars; built with Xcode 27.

**1.3.1 (build 40):** device registration heals itself; the app never deletes API keys or tokens on its own; the Files/Finder location row tells the truth and names the exact switch when the extension is off after an update (with *Open System Settings* on the Mac); iCloud rows always visible and a readable `servers.json` in iCloud Drive › Unraid Drive; *Diagnostics and log* (rotating log of app and extension, debug logging, shareable report without secrets; Apple TV sends its log to the server); Apple TV header shows icons only; the Mac registers as a login item; built with Xcode 27 for the current system look.

**1.3 (build 36):** a server opens its shares directly on every device, with a gear for its settings (Dashboard, Shares to show, connection test, credentials; Remove on Apple TV); share roots are not selectable; the Apple TV dashboard shows the gateway container; all text follows the system font and size.

**1.3 (build 35):** transient network errors (connection refused/reset, a dead VPN interface, a Wi-Fi hand-over) are retried twice before the Files app / Finder sees them.

**1.3 (build 34):** the Files / Finder location is checked and rebuilt automatically on the first launch and after every update (connection check included); the manual Refresh and Rebuild rows are gone.

**1.3 (build 33):** multi-selection in the explorer on every device (Copy, Cut, Move…, Copy to…, Download, Share…, Delete on the whole selection; Apple TV too), *Download* of files and folders to a place you choose, and on the Mac *Start without a window* (menu bar only, or menu bar + Dock).

**1.3 (build 32):** Move… and Copy to… confirm the destination with a fixed *Move here* / *Copy here* button (on the Mac the confirmation was not reachable); one *Open* entry for every file (no more *Play with mpv*).

**1.3 (build 31):** Mac — fixed the crash when playing MKV, AVI and the other mpv formats (the notarized app was killed by the hardened runtime as soon as the video loaded: mpv's LuaJIT scripts are now off on every platform).

**1.3 (build 30):** restore first — a new or reinstalled device finds the configuration saved in iCloud, restores it and registers itself on the gateways again (same device id after a reinstall, thanks to iCloud); Apple TV shows what waits in iCloud and receives every server with one pairing code; the real reason when a video cannot stream (Cloudflare Access login, revoked device, gateway error) instead of "unrecognized file format", streams on media tickets that outlive the session token; Rename and New folder on Apple TV.

**1.3 (build 29):** a Files-style explorer inside the app on every device (list/icons, sort, search, info, new folder, upload, rename, copy/cut/paste, move, share, delete), Quick Look plus mpv (MKV, AVI, WebM, FLAC…), EPUB, CBZ and ZIP viewers; on Apple TV also text/NFO/CSV and PDF viewers, Infuse/VLC hand-off, and mpv behind Cloudflare Access. **1.2 (build 23):** choose which shares to show (Files, Finder, Shortcuts, Apple TV); permission errors carry the gateway's explanation (folder, owner, mode, fix; unraid-gateway 0.5.5+). **1.1 (build 20/21):** Shortcuts and Siri actions, notifications when the gateway is unreachable or a file could not sync, walkthrough at every update with iCloud restore, app colour applied to the whole app, Apple TV app. Full history in [changelog.md](changelog.md); server side in the [unraid-gateway changelog](https://github.com/sidimam/unraid-gateway/wiki/Changelog).

## Project layout

```
UnraidDrive/
├── project.yml                  XcodeGen spec (run `xcodegen generate`)
├── App/                         SwiftUI app (servers, dashboard, browser, walkthrough)
├── FileProvider/                File Provider extension (items, enumerators, stable ID index,
│                                activity log; macOS: sidebar symbol + extension icon)
├── Packages/UnraidGatewayKit/   Shared Swift package: gateway client, models (profiles with credentials), legacy Keychain,
│                                dashboard query, offline demo gateway (URLProtocol)
├── Screenshots/                 App Store screenshots (iPhone 6.9", iPad 13", visionOS, Mac)
└── wiki/                        Source of the GitHub wiki pages
```

## Build

Requirements: Xcode 26, [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
xcodegen generate
open UnraidDrive.xcodeproj
```

Set your team in `project.yml` (`DEVELOPMENT_TEAM`) and change the bundle identifier prefix and the app group (`group.com.sdimambro.unraid-drive` in `project.yml` and `AppGroup.identifier`) if you fork.

Command line:

```bash
xcodebuild -project UnraidDrive.xcodeproj -scheme UnraidDrive \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
xcodebuild -project UnraidDrive.xcodeproj -scheme UnraidDrive \
  -destination 'generic/platform=visionOS Simulator' build
xcodebuild -project UnraidDrive.xcodeproj -scheme UnraidDrive \
  -destination 'platform=macOS' build        # copy "Unraid Drive.app" to ~/Applications to test the Finder location
cd Packages/UnraidGatewayKit && swift test
```

Launch arguments (Debug): `-openServer` opens the first configured server; `-seedDemo` adds the demo server; `-rebuildDomains` re-registers every location; on the Mac `-panelPreview` shows the menu bar panel in a window, `-openActivity` the Activity window and `-openStatus` the Status page (screenshots).

## How the File Provider works

- Items are addressed on the gateway by **path**; the extension keeps a small persistent index mapping stable UUID identifiers to paths so renames and moves keep their identity.
- The **root** lists the mounted shares (read-only level); shares cannot be renamed or deleted; inside a share everything is allowed.
- **Change tracking** uses `GET /fs/changes` with the paginated `since`/`after` cursor encoded in the sync anchor; deletions are detected by re-listing changed directories against the last known listing.
- Uploads above 16 MB use the gateway's resumable protocol in 8 MB chunks (also keeps every request under Cloudflare's 100 MB body limit).

## Roadmap

- [x] macOS (File Provider for Finder, menu bar panel)
- [ ] Thumbnails via a gateway endpoint
- [ ] Container start/stop from the dashboard (ADMIN key)
- [ ] Per-share read-only flag surfaced in the UI
- [ ] Localisation (Italian first)

## Privacy

No analytics, no accounts, no developer servers: see [PRIVACY.md](PRIVACY.md) (also published at https://sidimam.github.io/unraid-drive/).

## License

MIT — see [LICENSE](LICENSE). Not affiliated with Lime Technology / Unraid; the icon is an original design.

## Release

`scripts/release.sh` archives, exports and uploads the iOS, visionOS, macOS and tvOS builds to TestFlight (`PLATFORMS="macOS tvOS"` to restrict); `scripts/make_dmg.sh` produces the Developer ID DMG for GitHub Releases and the Homebrew cask (needs `ASC_ISSUER` in the environment and the App Store Connect API key in `~/.appstoreconnect/private_keys/`). Both keep archives, intermediates and exports outside the repository, in `DD_ROOT` (default `~/Library/Caches/UnraidDrive-build`): a checkout inside Google Drive or another syncing folder gets extended attributes on the build products and CodeSign refuses them. `AppStore/store_meta.py` holds the localized App Store listing texts. `scripts/asc_submit.py <build> <step> [--yes]` drives the App Store Connect API step by step (`status`, `cancel`, `versions`, `texts`, `review`, `submit`, `all`): it withdraws waiting submissions, creates or renames the versions with the build, writes the listing texts and What's New, and submits every platform for review; without `--yes` it only prints what it would do.

**Signing (build 40+).** Release and DeveloperID configurations sign manually with the profiles created through the App Store Connect API and kept in the recovery kit (`MacDistribution/`): install them by copying each file as `<UUID>.mobileprovision` / `.provisionprofile` into `~/Library/Developer/Xcode/UserData/Provisioning Profiles`. Xcode-managed team profiles cannot be refreshed from `xcodebuild` when a capability changes (the iCloud container of build 39 was the case). Entitlements: the iOS and tvOS files are generated by XcodeGen from `project.yml` — edit the `properties` there, never the files; the Mac files `App/UnraidDrive-macOS.entitlements` (App Store) and `App/UnraidDrive-macOS-DeveloperID.entitlements` (Homebrew DMG) are hand-maintained. Apple grants iCloud Drive containers only to App Store apps, so the Developer ID build drops the container entitlement and reads the folder iCloud Drive syncs from the other devices instead. `AppStore/testflight_notes.py <build>` sets the TestFlight *What to test* of every platform build once App Store Connect has processed it. A Developer ID archive that fails with *A timestamp was expected but was not found* only hit a hiccup of Apple's timestamp server: run `make_dmg.sh` again.
