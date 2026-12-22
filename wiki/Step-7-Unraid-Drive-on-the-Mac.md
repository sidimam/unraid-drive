# Step 7 — Unraid Drive on the Mac

The same app runs on macOS 14 or later (Universal Purchase: one App Store download for iPhone, iPad, Vision Pro and Mac). On the Mac it behaves like the other cloud drives: your servers are **locations in the Finder sidebar** and a **menu bar panel** shows what is going on.

## First launch

1. Install Unraid Drive: from the **Mac App Store** (universal purchase), with **Homebrew** (`brew install --cask sidimam/tap/unraid-drive`) or from the **DMG** on the [GitHub Releases](https://github.com/sidimam/unraid-drive/releases/latest) page (Developer ID signed and notarized; drag the app into Applications). Then open it.
2. Add your server as on iOS (**Add a profile** on the welcome screen, later Settings › Profiles → gateway URL, API key, optional Unraid login and Cloudflare Access token). The app then opens on the share list; the gear in the header is Settings, and the menu bar panel's *Preferences…* opens the same screen. If you enabled iCloud sync on the iPhone, the server list arrives by itself; the secrets arrive through **iCloud Keychain** — if that is off on the Mac, the app asks for the API key again (the Finder shows *"has not signed in"* with a **Sign in…** button until you do).
3. macOS asks you once to allow the extension: **System Settings › General › Login Items & Extensions › File Providers → Unraid Drive**. The menu bar panel and the server page show a banner with a button that opens the right pane until it is enabled.
4. Open the Finder: under **Locations** you find *Unraid Drive – ‹server name›* with the shares inside. Files download when you open them (cloud badge = on the NAS only).

The location lives in `~/Library/CloudStorage/UnraidDrive-‹server›`, so any Mac app and the Terminal can use the files.

## Menu bar panel

Click the Unraid Drive glyph in the menu bar (1.5.9: laid out like the system's own menu bar extras):

- **Status** — the health dot and one line under the app name (*Up to date*, *Sync paused*, *Warnings*…). Click it for the **Status** page: every check (gateway, credentials, Finder location, transfers, device registration, shares, sync) with a green tick or the problem and the button that fixes it.
- **One large tile per server** — opens its folder in the Finder.
- A card appears **only when something needs you** (location disabled in System Settings, credentials missing, sync paused), with the button that fixes it; the folder syncs are listed when there are any.
- **⏸ / ▶** pauses and resumes all locations (the Finder greys them out while paused).
- **⚙ gear** — Settings… (⌘,), **Activity…** (a window with every download, upload, new folder, rename and deletion, with size and time; *Errors* keeps only what failed; *Clear* empties it), Offline files… (space used on this Mac per server, *Free up space*), About, Help, Send feedback, **Launch at login**, **Show only in the menu bar**, **Start without a window**, **Theme**, **App colour**, Quit.
- **Open Unraid Drive** and **Refresh** at the bottom (Refresh asks the Finder to re-read every location and reloads status and health).

## Main window (1.5.9)

The window looks like the Finder: in the sidebar the server's **Overview** (with the health dot) and its shares; on the right the folders, or the Overview page — status in one line (click it for the Status page), shares to show, sync, then system, array, the shares (folded) and the gateway container, laid out like System Settings. *Open in Finder* and the other actions (Test connection, Edit server or credentials, Rebuild the Files location) are in the toolbar. With several profiles the server name at the top of the sidebar switches between them. **Settings** is the app's own Settings window: *Unraid Drive › Settings…* or ⌘,.

*Show only in the menu bar* turns Unraid Drive into a menu-bar app: no Dock icon, the panel is the entry point and *Open Unraid Drive* brings the window back. *Start without a window* (build 33+) launches the app minimized — menu bar only, or menu bar plus Dock icon when the Dock icon is kept — with no window; *Open Unraid Drive* in the panel or a click on the Dock icon opens it. Launching at login always starts this way; a first launch, or a new build whose walkthrough is due, still opens the window. Theme, language and icon colour are the same settings as on iOS (Settings › General); on the Mac the icon colour applies to the Dock icon while the app runs.

On the first launch and after every update the app checks the gateway and rebuilds the Finder location by itself (server page › *Finder location: checked and rebuilt automatically*). The Finder location lists only the shares ticked under the server page › **Shares to show** (Preferences… from the menu bar panel opens the app). Hiding a share removes it from the sidebar folder; ticking it again brings it back.

## Everyday operations

| You want to… | Do this |
|---|---|
| Open a file | double-click. It downloads first (cloud badge), then opens |
| Copy files to the NAS | drag them into the share folder; the upload starts at once (Activity shows it) |
| Keep a file offline | right-click → **Download Now**; the system may evict rarely used copies when space runs low |
| Free space on the Mac | right-click → **Remove Download**, or **Offline files… → Free up space** in the menu bar panel |
| Rename, move, delete | as with any folder; the change goes to the NAS and appears on the other devices within minutes |

## Troubleshooting on the Mac

- **"Unraid Drive – ‹server› has not signed in"** with a **Sign in…** button: the Mac has no API key for that server. Click the button (or open the app): the credentials sheet appears; enter the key (and Unraid login) and the Finder resumes.
- **The location is greyed out / "Disabled in System Settings"**: enable *Unraid Drive* under System Settings › General › Login Items & Extensions › File Providers.
- **Sidebar shows a plain folder icon**: the Finder caches the icon; restart the Finder (⌥-right-click its Dock icon → Relaunch) or log out and in.
- **Nothing syncs**: check the panel is not paused (▶ button), then *Refresh*; gear › *Activity…* › *Errors* shows what failed and why.

## When something does not work (build 37+)

Open the server's **Overview** (sidebar) and click the status line for the **Status** page, or read the **Finder location** row: *Needs your attention* means the Finder extension is switched off — the button **Open System Settings** takes you to General › Login Items & Extensions › File Providers; turn *Unraid Drive* on and the location comes back by itself. **Test connection** checks gateway, key, shares, write access and the location and explains each failure; **Copy report for support** puts the results, the app and device details and the last log lines on the clipboard, without any secret. The full log lives in Settings › **Diagnostics and log** (with *Show log files in Finder* and a *Debug logging* switch).

## Folder sync and Photos backup (1.5)

Beyond the Finder location, the Mac can keep whole folders aligned with Unraid (two-way or one-way, with conflict and deletion policies) and back the Photos library up: *Settings › Profiles › server › Sync*. The menu bar panel shows every pair with its progress. Details in [Sync and backup](Sync-and-Backup).
