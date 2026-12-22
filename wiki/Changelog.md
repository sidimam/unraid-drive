# Changelog

All notable changes to Unraid Drive. The server side has its own changelog in [unraid-gateway](https://github.com/sidimam/unraid-gateway/wiki/Changelog).

## 1.5.9 (build 55) — 2026-12-22

- **Mac: Help and what's new works again.** In Settings it closes the Settings window and opens the walkthrough on the main window, bringing it back if it was closed; the walkthrough's *Skip* button sits next to *Back* and *Next*, so the sheet fits the window.

## 1.5.9 (build 54) — 2026-12-22

- **A native Mac app.** The window has a Finder-style sidebar with the server's Overview and its shares; Settings is its own window (⌘,); the Overview is laid out like System Settings, with Open in Finder and the other actions in the toolbar and the shares folded.
- **Menu bar panel, cleaner.** The health dot with one line (click: the full Status page), a large tile per server that opens it in the Finder, a card only when something needs you; the activity moved to its own window (gear › Activity…, with an Errors filter).
- **Status page.** On every device the health dot shows one line and opens a page with every check — gateway, credentials, Files/Finder location, transfers, device registration, shares, sync — and the button that fixes each problem.

## 1.5.8 (build 53) — 2026-12-19

- **Settings like the system Settings.** On iPhone, Settings opens on a list of topics — Profiles, General, Notifications, Pair an Apple TV, iCloud, Diagnostics and log, Help and what's new, App info — and each topic opens its own page with the options (drill-down, like iOS Settings).
- **Two columns on iPad, Vision Pro, Mac and the open iPhone Duo.** Topics on the left, the page on the right, drilling down inside the right column, like iPadOS Settings; on iPad Settings opens full screen.
- **Explanations behind (i).** The long texts under each section are now behind an (i) button on each page.

## 1.5.7 (build 52) — 2026-12-08

Maintenance release.

- **Memory in use is right.** System information › Memory › *In use* showed Unraid's `metrics.memory.used`, which is total minus free and so counts the file cache and the ZFS ARC (61 of 62 GB on a NAS whose dashboard says 25 %). It now shows total − available, on iPhone, iPad, Vision Pro, Mac and Apple TV. The dashboard's Memory gauge was already right. Same fix as unraid-gateway 0.18.5 for its web UI.
- **Dashboard in your language.** *CPU load*, *Memory*, *Used … of …* and the shares' *… used* were in English on every language; now translated (Italian, Spanish, French, German, Chinese, Arabic), on Apple TV too.
- The tvOS App Store listing now says the TV pairs with an 8-character code (it still said 6 digits).

## 1.5.6 (build 51) — 2026-12-06

Security release, from the audit of 5 December 2026.

- **The configuration synced through iCloud is encrypted.** Profiles and their credentials are saved to iCloud Drive › Unraid Drive › `configuration.unraiddrive`, sealed with AES-GCM under a key derived with PBKDF2-SHA256 (200,000 rounds, random salt per file) from a random configuration password (90 bits). The password lives in iCloud Keychain, end-to-end encrypted, so every device of the same Apple Account opens the file by itself; Settings › iCloud › *Configuration password* shows it after Face ID, Touch ID or the passcode, and lets a device without it (an Apple TV, iCloud Keychain off) type it. The same sealed blob is kept in iCloud key-value storage (`config.vault.v1`) for Apple TV, which has no iCloud Drive. A device never creates a new password while iCloud holds an encrypted copy it cannot open, and a profile it has without credentials never erases those another device sealed (`ConfigVault`, `ConfigPassword`, `CloudSync`, `CloudDocumentsStore`).
- **No more credentials in clear.** Until 1.5.5 the API key, the Cloudflare token and the Unraid password sat in the app group defaults (backups, the Mac group container) and in iCloud key-value storage (`servers.v1`, `credentials.v1`; end-to-end only with Advanced Data Protection). Now the app group keeps the profiles without them and the credentials are in the Keychain (this device only, after first unlock, shared with the extensions); a credential the Keychain refuses stays where it was rather than being lost. At the first launch of 1.5.6 they move to the Keychain, the encrypted file is written, `credentials.v1` and the readable `servers.json` are deleted and `servers.v1` is rewritten without them (`ServerStore.moveSecretsToKeychain`, `KeychainStore.credentials`). A device still on 1.5.5 writes them in clear again until it is updated.
- **Apple TV pairing.** 8-character code from 32 letters and digits (was 6 digits); the key-value store key is a slow hash of the code (`tv.pair2.<PBKDF2>`, it used to contain the code), the blob key is PBKDF2-SHA256 with a random salt, and the TV refuses blobs older than 15 minutes. Phone and TV must both be on 1.5.6. The TV asks for the configuration password when iCloud Keychain does not bring it.
- **Shortcuts.** *Upload file*, *Get file* and *List folder* require the device to be unlocked (`authenticationPolicy = .requiresAuthentication`).
- **Plain http.** The gateway URL field warns that http is not encrypted (the API key travels in clear at sign-in) and is for the home network only.

## 1.5.5 (build 50) — 2026-11-30

Maintenance release.

- **No trash lookups in Files and the Finder.** Unraid Drive locations now tell the system they have no trash (`supportsSyncingTrash = false`, iOS 18 / macOS 15 / visionOS 2 and later): deletions on the NAS are final and the extension never had a trash, but the system kept asking for one and logged "could not get the provider trash". Existing locations pick the change up on the first launch of 1.5.5, when each location is rebuilt once.
- **Developer ID G2.** The Mac app distributed outside the App Store (GitHub DMG, Homebrew cask) is signed with a new *Developer ID Application* certificate from Apple's *Developer ID Certification Authority (G2)*; the previous certificate expires on 1 February 2027. Builds already installed keep working.
- App Store: China mainland compliance declarations filled in (no generative AI services, no features that need a security assessment).

## 1.5.4 (build 49) — 2026-11-09

Two columns on the big screens, and the iPhone Duo used like a small laptop.

- **Two columns on iPad, Vision Pro and the open iPhone Duo.** At regular width the explorer splits in two: the shares of the current profile in the sidebar (with the health dot that opens the dashboard, the profile switcher and Settings), the folders of the chosen share on the right. Until 1.5.3 these devices showed the iPhone's single column, one screen per folder. The iPhone and the closed iPhone Duo keep the single column.
- **iPhone Duo half open ("laptop" posture).** With the phone standing half open, the folders fill the half above the fold and the half below becomes a control deck: profile, health and Settings, where you are (every level of the path is a button, plus *Up*) and the shares, one tap each. The posture comes from the system's hinge API (iOS 27.1+), the same used by aMule Remote 1.5.
- **The folder follows the device.** The three layouts share one route — the chain of folders from the share down — so opening, closing or folding the iPhone Duo, or resizing the window on iPad, keeps you in the folder you were in. Handoff and *Open where I left off* land in the same place in every layout.
- Under the hood: folder links are now value-based (`FolderRoute`), new `SplitExplorer`, `ShareSidebar`, `HingeDeckLayout` (`App/Views/AdaptiveLayout.swift`) and `HingeMonitor` (`App/HingeMonitor.swift`). Debug launch arguments for regression runs: `-openPath /share/folder` and `-hinge closed|partial|open`. Mac and Apple TV unchanged.

## 1.5.3 (build 48) — 2026-11-01

The configuration synced with iCloud is complete again — credentials included — on a new iPhone or after a reinstall from scratch.

- **Credentials live in the profile.** The Unraid API key, the Cloudflare Access service token (Client ID and Client Secret) and the optional Unraid user and password are now part of the profile, like its name, URL and shares, and travel with it through your iCloud. Until 1.5.2 they were separate Keychain items that reached iCloud Keychain only if iCloud sync was already on when they were saved (never re-checked afterwards): a new or reinstalled device got the profiles but not their API key and Cloudflare headers, and asked to sign in again.
- **iCloud copy.** The profiles go to iCloud Key-Value Storage with their credentials (`servers.v1`) and again, by profile id, under a second key (`credentials.v1`) that older app versions never rewrite, so a device still on 1.5.2 cannot strip them. Copies are merged per field: the newest credentials win, a copy without credentials never erases them. The readable `servers.json` in *iCloud Drive › Unraid Drive* still has everything **but** the credentials.
- **Automatic move.** At the first launch of 1.5.3 every profile still relying on the Keychain gets its credentials copied in (local or iCloud Keychain items, whatever this device can read) and the result is pushed to iCloud. The old Keychain items are left in place for older versions on your other devices; the gateway session cache stays in the Keychain, this device only.
- **Restore = ready to use.** A fresh install finds the profiles complete: no waiting for iCloud Keychain, each device registers itself on its gateways right away. *Edit server* shows the stored credentials instead of empty fields.
- **Apple TV without pairing.** A new or reset Apple TV with complete profiles in iCloud offers **Use the iCloud configuration**: the profiles arrive with their credentials and the TV registers on each gateway. Pairing by code still works (and is still needed for profiles saved by a version older than 1.5.3, until that device updates).
- Messages: a profile without credentials now says so and points to *Edit*, instead of "missing from the Keychain".
- **App Store:** the *What's New* text is now one generic sentence in every language ("We update the app regularly to fix bugs, optimize performance and improve the experience."); the details of each release stay in this changelog, in the GitHub releases and in the TestFlight notes (`RELEASE_NOTES` in `AppStore/store_meta.py`).
- Kit: `ServerConfig` credential fields, `hasCredentials`, `setCredentials`, `withoutSecrets`, `mergingSecrets(from:)`, `ProfileCredentials`, `ServerStore.migrateSecretsFromKeychain()`, `CloudKeys.credentials`; `KeychainStore` reduced to legacy reads, removal and the session cache. Tests: profile round trip, 1.5.2 profiles decode, merges (stripped copy, newer set), credentials map, factory. Verified on simulators: 1.5.2 → 1.5.3 upgrade (credentials moved), uninstall + empty Keychain + reinstall (profiles restored complete, device registered), Apple TV adoption from iCloud, Vision Pro.

## 1.5.2 (build 47) — 2026-10-25

Urgent fix for the Files app on iPhone and iPad.

- **Files: "Content unavailable — unknown error" fixed (iPhone, iPad, Vision Pro).** The Files extension kept an index of every item the gateway ever reported — every file that changed anywhere on the NAS, downloads in progress included — plus the listing of every folder ever opened, and loaded it all at launch. iOS gives a Files extension a hard 20 MB memory limit: once the index grew past it (a 7–8 MB file takes about 50 MB to load), the system killed the extension before its first request and Files showed the location with an error badge. The index is now a bounded cache (2,500 items and 6,000 folder names, least recently used dropped, about 400 KB on disk); paths missing from it are asked to the gateway. An oversized index left by an older build is discarded at launch without being read, so Files works again as soon as 1.5.2 is installed. The working set reports only changes in folders the system already knows.
- **Rebuild the Files location** in *Settings › Profiles › server*: removes the location and registers it again (fresh database and cache), with a confirmation. The remedy when Files shows "Content unavailable" for a server.
- Measured on the Mac with the extension's own index code: a 60,000-item history now ends in a 390 KB index (was unbounded) and loading it costs a few hundred KB.

## 1.5.1 (build 46) — 2026-10-22

Two devices on the same folder, and a File Provider that stops knocking.

- **Sync conflicts between your own devices.** An iPhone and an iPad (or any two devices of the same user) can sync into the same Unraid folder. Before deciding anything about a file that exists on both sides, the engine now compares a **quick content fingerprint** with the gateway (unraid-gateway 0.16 `/fs/hash`: first and last MiB plus the size, whole file under 2 MiB): same bytes → the file is recorded as in sync and **nothing is transferred, no conflict is raised**, whatever the dates say. Only files that really differ follow the pair's rule. The check is on by default (*Skip identical files (quick checksum)* in the pair's settings) and falls back silently to the old behaviour with an older gateway.
- **New rule: "This device wins (overwrite)"** — its copy replaces the Unraid one (in an Unraid → device pair, Unraid wins). The rule picker is now available for **Downloads sync** too, not only for folder pairs. *Newest wins* in a one-way pair no longer pulls the Unraid copy into a device → Unraid pair (nor pushes into an Unraid → device one): the newer copy on the side the pair never writes to is simply kept and recorded.
- **The gateway shows the rule**: each pair is registered with its conflict policy and fingerprint flag; the web UI prints them in the sync cards (user and device detail), so you can see from the server how each device resolves a clash on the same folder.
- **File Provider: no more sign-in storm.** The extension signed in to the gateway again for every single item it listed when the session had no per-share permissions (API-key-only profiles): one *Sign-in* every 3–6 seconds in the gateway log, 500+ "logins" per device. Fixed: the extension logs in once per process, and the **session is now cached in the Keychain** (token, user, share permissions, this device only, invalidated when the API key changes) so a relaunched extension or the app reuses it instead of logging in again; a 401 still triggers one transparent re-login. Together with unraid-gateway 0.15/0.16, the device log and the Logins counter now count sessions, not requests.
- Kit: `GatewayClient.fingerprint(_:quick:)`, `QuickFingerprint.md5(of:)` (same bytes as the gateway's `Fingerprint()`), `SessionCache` / `CachedSession`, `permissionsKnown`; `SyncPair.hashCheck` (default on, pairs saved by 1.5 decode fine). Tests: fingerprint layout, legacy pair decoding, two-device sync against a local gateway.

## 1.5 (build 45) — 2026-10-21

Your folders and photos, kept on Unraid — and the gateway knows about it.

- **Folder sync (Mac).** *Settings › Profiles › server › Sync › Add a sync*: a folder of this Mac and a folder of Unraid kept aligned through the gateway. Direction (Mac → Unraid, Unraid → Mac, two-way), what to do when a file changed on both sides (newest wins, keep both with a rename, keep the existing copy, ask), whether deletions are mirrored or kept, exclusion patterns (`.DS_Store` and partial downloads always), schedule (continuous: the folder is watched and a pass runs every 15 minutes; hourly; daily; manual). Three-way comparison with the state of the last run, downloads land next to the final name and are moved into place, nothing ever crosses the Mac for Unraid → Unraid work. The menu bar panel shows every pair with its progress and last result; *Run now* and *Recent files* on each pair.
- **Photos backup (Mac, iPhone, iPad, Vision Pro).** Originals of photos and videos (RAW, HEIC, both halves of a Live Photo), incremental by asset, into `<folder>/<year>/<year-month>/`, plus an `albums.json` with your albums. iCloud-optimised originals are fetched on demand. Nothing is ever deleted on Unraid. On iPhone and iPad it also runs in the background (processing task) when the system allows, with a Wi-Fi-only option.
- **Downloads sync (iPhone, iPad, Vision Pro).** Pick the Downloads folder (or any folder) once; what appears there is sent to Unraid.
- **The gateway keeps the registry** (unraid-gateway 0.14): every pair is registered with its direction and last run, each run is reported with the files that moved, and the web UI's new *Users* view shows — per Unraid user — the devices, their syncs and the files they moved, with a switch to **pause a sync on the gateway**: the app sees it at the next run, shows the pair as paused and cannot override it. The health dot reports paused pairs and failed or partial runs, with *Open Sync* as the action.
- **Share extension "Save to Unraid Drive"** (iPhone, iPad, Vision Pro, Mac): from the share sheet of any app — files, images, movies, text and links — pick the profile and the folder (last destination preselected, recent ones at hand, new folder on the spot) and upload. Text becomes a `.txt`/`.md`, a link a `.webloc` or, if you ask, the file it points to.
- **Continuity.** Handoff between iPhone, iPad, Mac and Vision Pro: the folder you are browsing on one device can be opened on another from its Dock / app switcher. *Settings › iCloud › Open where I left off on another device*: at launch, the app opens the folder another device opened in the last hour.
- **Finder shows new files sooner (Mac).** The folders you opened in the last 15 minutes are re-listed live by the extension every 30 seconds and what changed on the NAS is pushed to the Finder (new files appear within about 30 s, deleted ones disappear), without waiting for the gateway's directory scan; an open folder is also re-listed live on every change pass. iPhone and iPad benefit the same way in the Files app.
- Recent move/copy destinations are shared with the share extension; a debug `-seedSync <local> <remote>` argument runs the engine against a local gateway; the kit gained an integration test of the sync engine.
- Requires unraid-gateway 0.14 for the registry and the Users view (pairs still run against 0.13, without the gateway-side pause).

## 1.4.2 (build 44) — 2026-10-14

The health dot is about Unraid Drive and its gateway, and nothing else — and every reason is explorable.

- **Health dot, redefined.** Green, yellow or red now reflect only what concerns Unraid Drive and unraid-gateway: the gateway answering and its own checks (shares mounted and writable, `/config`, user-auth prerequisites — read from the new `GET /api/v1/health` of gateway 0.13), the credentials in the Keychain, the Files/Finder location (needs you → red, check pending → yellow), failed uploads/downloads in the last 24 hours, and the device registration after an iCloud restore. Unraid's array, disks, parity, load and notifications are information in the dashboard and never colour the dot. Each warning or error is listed under the dot on the profile page with the action that fixes it (*Open System Settings*, *Check now*, *Edit server or credentials*, *Open Diagnostics and log*, *Connect again*). Same on Apple TV.
- **Mac menu bar panel.** The dot in the panel's header is the worst of your profiles' health, with the same rules (the 1.4.1 panel still coloured it from Unraid's notifications); its Notifications tab is gone — the panel has *Home* and *Activity*.
- **Selection circles on the Mac.** In selection mode every row shows the circle / checkmark, like iPhone and iPad; on Apple TV the circles in list and grid were verified (debug launch arguments `-tvSelecting` and `-tvGrid` for the regression screenshots).
- **No walkthrough when a profile exists.** The walkthrough appears only on the very first run, when no profile is configured; after an update the app opens straight on the folders. *Settings › Support › Help and what's new* reopens it.
- **Move / copy picker.** A **New folder** button creates the destination on the spot and enters it; a **Recent destinations** section lists the last folders you moved or copied to on that server (kept per server, up to ten, shown once you used at least two).
- Copy and move were already server-side (the gateway performs them; nothing crosses the client): confirmed and documented.
- Requires nothing new from the gateway; with unraid-gateway 0.13 the dot also reads the gateway's own checks.

## 1.4.1 (build 43) — 2026-10-09

- **System information:** the Unraid API reports memory module sizes in KiB; installed memory and modules were shown 1024× too small.
- **Unraid's notifications are the NAS's business, not the app's.** The health dot no longer turns yellow or red for unread Unraid notifications, and the *Unread notifications* row is gone from the dashboard (iPhone, iPad, Vision Pro, Mac and Apple TV). unraid-gateway 0.12.2 does the same in its health.

## 1.4 (build 42) — 2026-10-08

One place for everything, and the files first.

- **The app opens on your folders.** With a profile configured, iPhone, iPad, Vision Pro, Mac and Apple TV start straight in the share list of the current profile (the explorer root). The old server list is gone as a home screen. With several profiles, a **Profile** menu in the header switches between them; the choice is remembered.
- **One Settings screen.** The gear in the explorer header is the only entrance. It opens Settings with a new **Profiles** section at the top: every Unraid server reached through its unraid-gateway, with its connection mode and credentials, marked *current* when it is the one the app opens on. Add a profile, open one for its dashboard, *Shares to show*, connection test, Files/Finder location and credentials, swipe to remove it. Below: app settings, iCloud, Support (Diagnostics) and App info, as before. *Shares to show* now lives only inside each profile (it used to be duplicated in the app settings), and the *iCloud Drive › Unraid Drive › servers.json* row is gone (the sync is unchanged).
- **First run.** Without any profile the app shows a welcome screen: *Add a profile*, *Restore from iCloud* when a configuration is waiting there, *Try the demo*. The walkthrough still appears at the first launch and after an update, and its pages now describe the new navigation.
- **Health dot.** A dot next to the title — green, yellow for warnings, red for problems — summarises the server: array state, disk status and temperatures, alert and warning notifications, CPU and memory load, the unraid-gateway container, and whether the gateway answers at all. It opens the profile page, whose first row lists the reasons behind a yellow or red dot. The same dot appears in Settings › Profiles and at the top of the Apple TV dashboard.
- **System information.** From the dashboard's System section: operating system, kernel, firmware, boot time, processor (cores, threads, clock, socket), installed memory and modules, mainboard, Unraid and API versions, GPUs and the network interfaces that matter. On Apple TV too.
- **Apple TV.** The gear now also lists the servers paired with the TV (pick the one the TV opens on), the pairing entry and the demo; the dashboard shows the health row and System information.
- **Mac.** The menu bar panel's *Preferences…* and *Add server…* open the unified Settings (and the Add a profile form) in the main window.
- Built with Xcode 27.1 for iOS 27, macOS 27, tvOS 27 and visionOS 27; checked on the iPhone Duo simulator (outer display, iOS 27.1 runtime).

## 1.3.2 (build 41) — 2026-09-30

- **Liquid Glass app icon.** The iPhone, iPad and Mac icons are now Icon Composer documents (`App/Icons/*.icon`, generated by `scripts/make_icons.py` from the same artwork): the drive and the bars are translucent glass layers over the icon's background colour, so the icon follows the system's Default, Dark, Clear and Tinted appearances on iOS 26+/macOS 26+. The coloured alternates (red, blue, teal, purple, graphite) are documents too. The previous PNG icon sets stay for iOS 17/18 and macOS 14/15.
- **Ready for iPhone Duo.** Following Apple's guidance for the foldable iPhone, every toolbar button has a title and a symbol (Help, Settings, Add server in the server list), so the system can show it vertically on the outer display, horizontally on the inner display or in the overflow menu. The app already lays out with size classes (compact on the outer display, regular on the inner one) and system containers; no fixed widths on iOS. The iPhone Duo simulator is not usable yet (the iOS 27.2 beta runtime excludes the device), so this was checked at the compact and regular size classes on iPhone and iPad.
- App Store descriptions updated to 1.3.2; What's New: bug fixes and improvements.

## 1.3.1 (build 40) — 2026-09-15

Version 1.3.1 because the Mac App Store approved 1.3 (build 36) on 15 September while this build was being prepared: a new build for macOS and visionOS needs a higher version. Build 40 replaces builds 38 and 39 (same day): they were signed without the iCloud Documents entitlement because the project generator rewrote the entitlement files.

- **Registration that heals itself.** When a gateway answers *device not registered* to an installation that has valid credentials, the app registers again on the spot (the gateway's registry was reset, or the device came back with an id the gateway never saw) instead of failing until you re-enter the secrets. Restoring from iCloud from Settings or the server list now also registers the device on every gateway (only the walkthrough did). The device id is written to iCloud only after a gateway confirmed it, so a fresh install whose iCloud data has not arrived yet can no longer overwrite the id the previous installation left there; the id iCloud remembers is adopted as soon as it arrives.
- **Secrets are never destroyed by the app.** Turning iCloud sync on or off, and restoring, used to delete all five Keychain items of a server and re-add only what could be read at that moment — a locked Keychain or an item still travelling through iCloud Keychain meant *the API key disappeared*. Every secret is now copied first and only then re-flagged, one by one; *Edit server* overwrites only the fields you filled in.
- **Files / Finder location: honest status and the right remedy.** The automatic pass records success only when the location really exists afterwards (it used to say *checked and rebuilt* after a rebuild whose re-registration had failed, and never tried again). When the extension is switched off — which macOS does after some updates — the server page says *Needs your attention* with the exact switch to flip (System Settings › General › Login Items & Extensions › File Providers, with an *Open System Settings* button) and the connection test says the same instead of *remove and re-add the server*; the pass leaves the location alone until the switch is on, then completes by itself.
- **iCloud rows always visible.** *Servers in iCloud*, *Sync now* and *Restore … from iCloud* are shown regardless of the switch (disabled when they do not apply); turning sync off no longer deletes the copy in iCloud that the other devices restore from — a new *Remove the configuration from iCloud* button does that on request. An empty local list is never pushed over a populated iCloud copy.
- **Diagnostics and log.** Settings › Support › *Diagnostics and log*: a rotating log (5 × 1 MB, never larger) written by the app and by the Files/Finder extension with errors, warnings and the main events — sign-ins, iCloud pulls/pushes, Keychain moves, location maintenance, device registration, connection tests. *Debug logging* adds every request to the gateway and the details of iCloud and Keychain operations. *Share log and report*, *Copy report* (app, device, servers without secrets, iCloud state, registered locations, last lines) and *Show log files in Finder*; the connection test has *Copy report for support*. Apple TV: *Diagnostics and log* behind the gear, with *Send log to the server* (a text file in `<share>/Unraid Drive/Logs/`).
- **Apple TV: icons only.** The explorer's header shows the symbols alone (gear, sort, grid, Select, New folder, Paste…); the name appears under the focused icon after a moment, the way tvOS reveals labels, and VoiceOver reads it.
- **Built with Xcode 27 for iOS 27, macOS 27, tvOS 27 and visionOS 27.** Bars, sheets and controls take the current system look on every platform; navigation titles use the system colour again (the accent stays on controls); the connection-test icons use the system symbol transitions. Deployment targets unchanged (iOS/tvOS 17, macOS 14, visionOS 1).
- **Homebrew (Developer ID) build on the Mac:** Apple grants an iCloud Drive container only to App Store apps, so this build reads and writes the `servers.json` that iCloud Drive syncs from your other devices (folder `~/Library/Mobile Documents/iCloud~com~sdimambro~unraid-drive`), and always keeps the list in iCloud key-value storage. The Settings row says so.
- Release builds now sign with the App Store profiles created through the App Store Connect API (the Xcode-managed profiles could not pick up the iCloud container).


## 1.3 (build 36) — 2026-09-12

- **A server opens its shares directly, on every device.** Tapping a server (iPhone, iPad, Vision Pro, Mac) or selecting it on Apple TV lands in the explorer at the share root; no more *Browse shares* row. A **gear** in the explorer's toolbar (header on Apple TV) leads to the server's settings: on Apple TV *Dashboard*, *Shares to show* and *Remove this server from the TV*; on the other devices *Open the Files app / Finder*, *Shares to show*, *Test connection*, the Files/Finder location status, *Edit server or credentials* and the dashboard sections. The explanatory banners (how to open the Files app, which formats play) are gone.
- **No search field at the share root** (it lists a handful of mount points); search stays inside the shares.
- **Share roots are not selectable.** Select mode is offered only inside a share (the roots are mount points: nothing to move, copy or delete), on every device.
- **Apple TV dashboard shows the gateway:** server URL, unraid-gateway version, the `unraid-gateway` Docker container with its state and image.
- **Apple TV:** the focused server row is readable again (black text on the white focus), and so are the settings rows.
- **System fonts everywhere.** No more fixed point sizes: every text and symbol uses the system text styles, so type and size follow the device settings (Dynamic Type on iPhone/iPad/Vision Pro, text size on Mac and Apple TV) — including the Apple TV EPUB reader and pairing code.

## 1.3 (build 35) — 2026-09-12

- **Transient network errors are retried.** Every request to the gateway (listing, download, upload, sign-in) now retries up to two times, after 0.4 s and 1.6 s, when the transport fails — connection refused or reset, DNS hiccup, a VPN interface that is up but dead, a Wi-Fi hand-over — before the error surfaces. Timeouts and cancellations are not retried. Why: on a Mac where a WireGuard tunnel was listed as disconnected but still owned the routes to the gateway's Cloudflare address, every first connection was refused and the system fell back to Wi-Fi only ~0.8 s later; the Finder extension gave up on the first refusal and showed *"Unraid Drive" ha riscontrato un errore* (File Provider -1005, server unreachable) while the app, retrying by hand, looked fine.

## 1.3 (build 34) — 2026-09-12

- **Files / Finder location maintained automatically.** On the first launch and after every update the app, by itself and for every server: checks the connection to the gateway with the stored credentials, **rebuilds the Files app / Finder location** (removed and registered again, so the system starts from a clean database that matches the extension) and nudges it. The manual *Refresh the Files app / Finder location* and *Rebuild the location* rows are gone; the server page now shows **Files location / Finder location: checked and rebuilt automatically (build N, date)**. If the gateway cannot be reached, or the credentials have not arrived from iCloud Keychain yet, the row says *Automatic check pending* with the reason and a *Check now* button, and the pass is repeated every time the app becomes active until it succeeds. A server you add gets a fresh location, so nothing runs for it until the next update.

## 1.3 (build 33) — 2026-09-12

- **Multi-selection in the explorer, on every device.** *Select* (toolbar button, or *Select* in an item's menu) turns on Select mode: tick as many files and folders as you like (*Select all* in the toolbar; ⌘/⇧-click on the Mac), the title counts them, and the bar at the bottom applies **Copy**, **Cut**, **Move…**, **Copy to…**, **Download**, **Share…** and **Delete** to the whole selection (one confirmation that names the count). The menu of a selected item offers the same actions. Operations run one item after the other with a progress line; a failure does not stop the rest and the errors are listed at the end (they were silent before when the folder was not empty). Paste handles several items too. On Apple TV: *Select* in the header or in the long-press menu, a checkmark per item, *Select all*, *Copy*, *Cut*, *Delete*, *Done*.
- **Download.** New in the item menu and in the selection bar: the files (folders included, recursively) are fetched from the gateway and the system asks where to save them — the Files picker on iPhone, iPad and Vision Pro, a Save panel on the Mac. *Share…* also takes several files at once.
- **Mac: start without a window.** New switch in Preferences › App settings and in the menu bar panel: the app launches in the menu bar only (with *Show only in the menu bar*) or in the menu bar plus the Dock, with no window; *Open Unraid Drive* in the panel or a click on the Dock icon brings it back. Launching at login always starts this way. A first launch, or a new build whose walkthrough is due, still opens the window.

## 1.3 (build 32) — 2026-09-12

- **Move… / Copy to… now confirm the destination.** The folder picker has a fixed bar at the bottom that names the folder that is open (*Destination: /documents/Invoices*) and a big **Move here** / **Copy here** button; at the root it explains that a share must be opened first. Before, the only confirmation was a *Choose* item in the toolbar of the pushed folder, which the Mac did not show inside the sheet — so a move could never be confirmed there. Cancel now closes the picker on every platform (it used to step back one folder).
- **One “Open” for every file.** The context menu no longer has *Play with mpv*: *Open* picks the right viewer by itself (mpv for MKV, AVI, WebM, FLAC…, the EPUB, comic and archive readers, Quick Look for everything else). *Quick Look* stays as a separate entry only where *Open* does something different.

## 1.3 (build 31) — 2026-09-11

- **Mac: crash when playing MKV, AVI and the other mpv formats — fixed.** The notarized app (Developer ID DMG and the App Store build alike) was killed by the hardened runtime as soon as a video loaded: mpv's built-in Lua scripts (stats overlay, console, ytdl hook, auto profiles) run on LuaJIT, whose generated code the kernel refuses (`SIGKILL — Code Signature Invalid` in `load_builtin`). The player now starts mpv with `load-scripts=no` (plus stats overlay, OSD console, auto profiles, OSC and ytdl off) on every platform; the app draws its own controls, so nothing is lost. Verified with the real MKV and AVI from the NAS on Mac, iPhone and Apple TV.

## 1.3 (build 30) — 2026-09-11

- **Restore comes first.** On a new or reinstalled device the walkthrough opens with the configuration found in iCloud (server names listed), restores it — server list from iCloud, API keys, Cloudflare service tokens and Unraid passwords from iCloud Keychain — and then **registers the device on every gateway again** (`login(register: true)`), waiting up to two minutes for the secrets to arrive; one status line per server (registered / waiting / error).
- **Same device after a reinstall.** The device id is remembered in iCloud Key-Value Storage per hardware (`identifierForVendor` on iPhone/iPad/Vision Pro/Apple TV, the platform UUID on the Mac): a reinstall on the same hardware comes back to the gateway as the *same* device, no duplicate in *Devices*. When that is not possible, unraid-gateway 0.9.1 marks the previous entry with the same name and user as **old** (last seen shown) instead of leaving two live entries.
- **Apple TV restore.** With a configuration in iCloud and nothing on the TV, the pairing screen says *Configuration found in iCloud: N servers* with their names and explains that the credentials arrive with the pairing code. The phone/Mac can now **send all servers at once** (Settings › Pair an Apple TV › *Send all servers*): the whole configuration lands on the TV in one go and the TV registers itself on each gateway. Older TVs keep working: the first server also travels in the legacy fields.
- **Video that does not start — the real reason.** Before mpv opens a file (Apple TV, iPhone, iPad, Mac) the app fetches its first byte with the same headers: a Cloudflare Access login page, a `401`, a revoked device or a gateway error are now reported as such instead of mpv's *unrecognized file format*. Streams use a **media ticket** (gateway 0.6+), so playback and seeking keep working after the session token expires; headers stay for Cloudflare Access.
- **Apple TV explorer:** *Rename* and *New folder* (on-screen keyboard), next to Copy, Cut, Paste, Delete (with confirmation) and Info.
- Apple TV registers with the name you gave it (Settings › General › About) so the gateway's Devices card tells the TVs apart.
- Build scripts: archives, intermediates and exports live outside the repository (`DD_ROOT`, default `~/Library/Caches/UnraidDrive-build`), because a checkout inside Google Drive gets extended attributes on the build products and CodeSign refuses them.

## 1.3 (build 29) — 2026-09-11

- **Device registration** (unraid-gateway 0.9+): each installation has a stable id; adding a server, editing its credentials or pairing an Apple TV registers the device on the gateway. When the admin removes the device there, the app is signed out with a clear message and only a new *Connect* (server → Edit server or credentials) registers it again; background logins never do. Older gateways ignore the extra fields.

- Every request tells the gateway which device and component is calling (`X-Unraid-Drive-Client`: app version, device family and OS, App / File Provider / Apple TV), so the gateway's new **Activity panel** (unraid-gateway 0.7+) can show who is connected and what is streaming. No identifiers beyond model family and OS version.

- **A real file explorer in the app, on every device.** *Browse shares* is now a Files-style explorer on iPhone, iPad, Vision Pro, Mac and Apple TV: list or icons, sort by name/kind/date/size, search in the folder, Info sheet (type, size, date, path, permissions), and on iPhone/iPad/Mac/Vision Pro the usual operations through the gateway with your Unraid permissions — new folder, upload from the Files picker, rename, **copy / cut / paste** between folders (the explorer's own clipboard, the gateway copies or moves on the NAS), move and copy with a folder picker, share/export a copy, delete (swipe or long press). On Apple TV: copy, cut, paste and delete from the long-press menu.
- **Opens far more files.** Quick Look for images, PDF, text, Office and Apple documents; **mpv** (libmpv + FFmpeg, LGPL, via MPVKit) for MKV, AVI, WebM, MPEG-TS, FLAC, OGG, Opus, WMA and the other formats AVFoundation cannot play, on iPhone, iPad, Mac and Apple TV; built-in readers for **EPUB** (text), **CBZ comics** and **ZIP** listings everywhere; on Apple TV also a text/NFO/Markdown/CSV viewer and a PDF page viewer (no PDFKit there).
- **Apple TV:** mpv now sends the same headers as the app (bearer token and Cloudflare Access service token), so it works behind Cloudflare Access too — this is what made MKV/AVI fail with "cannot play" on TVs whose gateway sits behind Access. Files the TV cannot open show their details and, when Infuse or VLC are installed, an *Open in Infuse / VLC* button (through the gateway's signed media link; behind Cloudflare Access the /media path must be excluded from the Access policy).
- Kit: `FileKind`, `ZipArchive` (stored + deflate) and `EPUBBook` shared by all apps, with unit tests.

## 1.2 (build 23; Apple TV build 25) — 2026-09-11

- **Apple TV plays everything.** Files AVFoundation cannot decode (MKV, AVI, WebM, MPEG-TS, FLAC, OGG, Opus, WMA, …) open in a built-in **mpv** player: libmpv and FFmpeg (LGPL build) through [MPVKit](https://github.com/mpvkit/MPVKit), the same engine as IINA and mpv, rendered with Metal and hardware decoding. Apple formats keep the system player; if it fails on a file, a button hands over to mpv. Play/pause and ±10 s with the Siri Remote. Streaming uses the gateway's new **media ticket** (unraid-gateway 0.6+): a signed, expiring URL for that file only, no credential in the URL.

- Apple TV: the buttons on the pairing screen (New code, Try the demo, Done) are readable again when focused — the system style painted both the focused button and its text in the app colour.

- **Choose which shares to show.** After connecting a server, in the walkthrough (a *Choose the shares to show* step lists every server), from Settings › *Shares to show* and from the server's details, tick the shares you want in the Files app, the Finder, Shortcuts and on Apple TV. The gateway still lists only what your Unraid user may see; this is a further filter, like the folder selection of Google Drive or OneDrive. Stored with the server, so it travels with the iCloud configuration and with the Apple TV pairing; hidden shares disappear from the Files/Finder location and come back when re-ticked. Apple TV has its own *Shares to show* per server.
- Activity log and error list keep the gateway's explanation of a "permission denied" (folder, owner, mode and the fix) next to the system message (needs unraid-gateway 0.5.5+).
- Walkthrough "What's new" updated. Right after an iCloud restore the shares list explains that the credentials are still arriving through iCloud Keychain and offers *Try again*.

All notable changes to Unraid Drive. The server side has its own changelog in [unraid-gateway](https://github.com/sidimam/unraid-gateway/wiki/Changelog).

## 1.1 (build 20) — 2026-09-11

- **Apple TV** (build 21, tvOS 17+): media browser and player through unraid-gateway with the user's permissions, dashboard, pairing by 6-digit code from iPhone/iPad/Mac (Settings › Pair an Apple TV; AES-GCM over iCloud Key-Value Storage), demo server.

- **Shortcuts and Siri** (App Intents): *Save clipboard to Unraid Drive*, *Upload file*, *Get file*, *List folder*, *Refresh Unraid Drive locations*, *Test connection*; phrases in 7 languages; visible in Spotlight.
- **Notifications**: when a gateway stops answering (and when it is back) and when a file could not be uploaded or downloaded by the Files app or the Finder. Managed from the system Settings; a *Notifications ›* row in the app opens them.
- **Walkthrough at every update**: features and what's new, iCloud step (restore the configuration found in iCloud, or turn sync on — one backup shared by iPhone, iPad, Vision Pro and Mac), notification permission. Every step can be skipped; iCloud stays available in Settings.
- **App colour**: titles, headers, toggles and the Mac menu bar panel follow the colour chosen for the icon (setting renamed from "Icon colour").
- **Mac**: Homebrew cask `sidimam/tap/unraid-drive` and notarized DMG on GitHub Releases; Finder location, menu bar panel, Offline files, Error list.
- Store texts: the requirement of unraid-gateway on the server stated up front.

## 1.0 (build 17) — 2026-09-09

- First release: iPhone, iPad, Apple Vision Pro and Mac (universal purchase).
- Files app / Finder integration through a File Provider extension backed by unraid-gateway: browse, open, save, move, rename, delete; on-demand download; resumable chunked uploads; change journal with stable ids (gateway 0.5+).
- Direct HTTPS or Cloudflare Access with a service token; per-user access with Unraid share permissions.
- Dashboard (array, shares, gateway container, notifications), connection test, demo server, iCloud configuration sync, 7 languages, System/Light/Dark theme, six icon colours, Home Screen quick actions, hourly background refresh.
- Mac: Finder sidebar location, menu bar panel (Home / Activity / Notifications, pause, Offline files, Error list, Launch at login, Show only in the menu bar).
