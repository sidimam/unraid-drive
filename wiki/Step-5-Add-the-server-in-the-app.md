# Step 5 — Add the server in the app

## 5.1 First launch

1. Open **Unraid Drive**. A short welcome walkthrough explains the four steps; swipe through it or tap **Skip**. You can reopen it any time with the **?** button of the welcome screen.
2. With no profile yet you land on the **welcome screen**: **Add a profile**, **Restore … from iCloud** (when a configuration is waiting in your iCloud account) and **Try the demo**. Since version 1.4 a *profile* is an Unraid server reached through its unraid-gateway, with its own connection mode and credentials; once one exists the app opens straight on its folders.

**Try the demo** adds a sample server with a few folders and files that live only on your device. It also appears in the Files app, so you can see exactly how the integration behaves before touching your NAS. Swipe left on it to remove it later.

## 5.2 Add your server

1. Tap **Add a profile** (on the welcome screen, or later in **Settings › Profiles**; the gear in the explorer header opens Settings — on iPhone a list of topics, each opening its own page; on iPad, Mac and Vision Pro two columns, topics on the left; the (i) on each page explains its options).
2. **Name**: anything, e.g. `Home NAS`. This is the name shown in the Files app.
3. **Gateway URL**:
   - from outside your home: the public hostname from Step 3, e.g. `https://unraidfile.example.com`
   - LAN only: `http://192.168.0.100:8484` — works only on your Wi‑Fi; **do not** use it if you want the shares on 5G.
   If you type without `https://`, the app adds it.
4. **Unraid API key**: paste the key from Step 2.
5. **Unraid user (optional)**: your Unraid username (e.g. `sdimambro`) and its password. The gateway checks them against Unraid's SMB service and then applies *your* share permissions: you only see the shares you may read, and read-only shares cannot be modified. Every family member can add the same gateway with their own user and see only their shares. Leave empty to use the container mounts as they are (unless the gateway is set to *required*).
6. **Connection**:
   - **Direct** — the normal case (LAN, reverse proxy, or Cloudflare Tunnel *without* Access).
   - **Cloudflare Access** — if you did Step 4. Two extra fields appear: paste `CF-Access-Client-Id` and `CF-Access-Client-Secret`.
7. Tap **Connect**. The app logs in to the gateway, which validates the key with Unraid. On success you briefly see *Connected* with your key name and role, and the sheet closes.

If it fails, the error is shown in red under the fields. The common ones:

| Message | Meaning | Fix |
|---|---|---|
| *The API key, or the Unraid username and password, were rejected* | key wrong or deleted; or wrong Unraid password | copy the key again; check the Unraid user's password (Users page in the WebGUI) |
| *This gateway requires an Unraid username and password* | the gateway runs with `USER_AUTH=required` | fill in the Unraid user section |
| *Cannot reach the gateway* | wrong URL, container stopped, tunnel down, or you are on LAN with an `https` URL that only resolves outside | open the URL in Safari on the same device first |
| *Too many failed attempts* | the gateway locked your IP after 5 wrong keys | wait 15 minutes |
| *Server error 403* on Cloudflare Access | wrong service token or the Access policy does not include it | redo Step 4.3 |
| The certificate is refused | self-signed HTTPS | iOS extensions require a real certificate: use Cloudflare or Let's Encrypt |

## 5.3 The server page

Tap the server to open its page:

- **Open in Files** jumps to the Files app.
- **Browse shares** is a quick built-in browser with preview.
- **System / Array / Shares / Docker** is a read-only dashboard fed by the Unraid API: hostname and version, CPU and memory load, unread notifications, array state and usage, parity check progress, disk temperatures, share usage, container states and update badges. Pull down to refresh.

## 5.4 Several servers

Repeat 5.2 for every Unraid server you have (Settings › Profiles › **Add a profile**). Each one becomes its own location in the Files app. The app opens on the *current* profile; with several profiles a **Profile** menu in the explorer header switches between them, and Settings › Profiles marks the current one. Swipe left on a profile in Settings to remove it.

### The health dot

Next to the title of the share list a small dot sums up the server: **green** all fine, **yellow** warnings (a disk above 50 °C, a parity check with errors, CPU or memory above 90 %, the unraid-gateway container not running), **red** problems (array not started, a disk that is not OK or above 60 °C, gateway unreachable or refusing the credentials). Unraid's own notifications are left to Unraid. Tap it to open the profile page: its first row lists the reasons, below it the dashboard with **System information** (operating system, processor, memory modules, mainboard, versions, GPUs, network interfaces).

## 5.5 Appearance and language

The gear icon in the explorer header opens **Settings** (profiles at the top, then the app settings). The *Appearance* section has a **System / Light / Dark** theme switch and a **Language** picker. The app ships in English, Italian, Spanish, French, German, Simplified Chinese and Arabic; with *System* (the default) it follows the language of your iPhone, exactly like the installer does. Forcing a language changes the interface immediately; a few texts provided by iOS itself (error messages from the network stack, formatters) switch at the next launch.

The same section has the **App icon** colour dots (Unraid orange, red, blue, teal, purple, graphite). The icon shows the three Unraid bars feeding a network drive, on purpose different from the unraid-gateway container icon (bars, arrow and gateway arch), and it follows the iOS light, dark and tinted Home Screen styles. Interface accents, headers and titles use the Unraid orange from unraid.net.

## 5.6 Keep the configuration after a restore (iCloud sync)

Settings › iCloud → **Sync configuration with iCloud** (on by default). When on:

- every **profile** — name, URL, connection mode, shares to show **and its credentials** (Unraid API key, Cloudflare service token Client ID + Client Secret, optional Unraid user and password) — is stored in your iCloud account, **encrypted by the app** (1.5.6+): **iCloud Drive › Unraid Drive › configuration.unraiddrive**, sealed with AES-GCM under a key derived (PBKDF2-SHA256) from a random **configuration password**;
- the configuration password is kept in **iCloud Keychain** (end-to-end encrypted): your devices open the configuration by themselves. *Settings › iCloud › Configuration password* shows it after Face ID, Touch ID or the device passcode — type it only on a device that does not have it, such as an Apple TV or a device without iCloud Keychain (the row then reads *Configuration password needed*);
- iCloud key-value storage keeps the profiles **without** credentials plus the same encrypted copy, for Apple TV (no iCloud Drive there); on each device the credentials are in the Keychain, never in clear in the app group;
- after restoring, replacing or adding an iPhone, iPad, Vision Pro, Mac or Apple TV signed in to the same iCloud account — or reinstalling the app from scratch — the app shows **Configuration found in iCloud**; *Restore* brings every profile back **ready to use** and registers the device on each gateway, Files app locations included.

Updating to 1.5.6: at the first launch the app moves the credentials into the Keychain, generates the configuration password (or finds the one another device created in iCloud Keychain), writes the encrypted file and removes the clear credentials that 1.5.3–1.5.5 kept in iCloud key-value storage and the readable `servers.json`. Update every device: one still on 1.5.5 writes the credentials in clear again until it is updated. When sync is off nothing leaves the device; *Remove the copy from iCloud* deletes the shared copy. The demo server is never synced. Requires iCloud (Key-Value Storage, iCloud Drive, iCloud Keychain) for your Apple Account.

## 5.7 Test the connection

Server page → **Test connection** runs five checks with a suggestion for whatever fails: gateway reachable (version, latency), API key accepted (identity, role), shares listed, write access (creates and removes a tiny temporary folder), Files app location registered. Use **Edit server or credentials** to fix URL, mode, key or token without deleting the server.

## 5.8 Removing a server

Swipe left on it in the list → **Delete**. This removes the profile with its credentials, the Files app location and the cached files. Nothing changes on the NAS.

→ Next: [Step 6 — Use your shares in the Files app](Step-6-Using-the-Files-app)


## 5.9 Choose which shares to show

Right after a server connects, the app shows the list of shares the gateway exposes to your Unraid user and lets you tick the ones you want. The walkthrough shown after every update has the same step for all your servers, and you can change the choice at any time from **Settings › Shares to show** or from the server page › **Shares to show** (the *All shares* switch restores everything). Only the ticked shares appear in the Files app, in the Finder on the Mac, in the Shortcuts actions and on Apple TV; the others are hidden, not removed — files stay on the NAS and the gateway keeps enforcing your Unraid permissions. The selection is stored with the server, so it follows the iCloud configuration to your other devices and is handed to an Apple TV when you pair it (the TV then has its own *Shares to show* screen). A share you hide disappears from the Files/Finder location within seconds; if it does not, use *Refresh the Files app / Finder location*.

## 5.10 Registered devices (gateway 0.9+)

When you connect a server, edit its credentials or pair an Apple TV, this installation registers itself on the gateway. The gateway's web UI (port 8484 › **Devices**) lists every phone, tablet, Mac and TV with its user and last activity; **Remove** signs that device out at once — the app shows "This device was removed from the gateway" — and only a deliberate *Edit server or credentials › Connect* on that device registers it again (the gateway can notify you when that happens). Lost a phone? Remove it there, then rotate the API key if needed.

### Reinstalling (build 30+)

A reinstall wipes the local data, not the registration on the gateway. Unraid Drive remembers the device id in iCloud per hardware (`identifierForVendor` on iPhone/iPad/Vision Pro/Apple TV, the platform UUID on the Mac): after a reinstall on the same hardware the app comes back as the **same device**, so *Devices* shows no duplicate. When the fingerprint is gone (all apps of the developer removed, new phone) the app registers with a new id and unraid-gateway 0.9.1+ marks the previous entry with the same name and user as **old** — its last seen date stays visible and it can be removed.

## Walkthrough, iCloud and notifications (build 18)

At the first launch and after every update the app opens a short walkthrough: the features and what's new, an **iCloud** step and a **notifications** step, then the four setup steps. Every step can be skipped.

- **iCloud**: on a fresh or reinstalled device with a configuration in iCloud, this step comes **first** (build 30+): *Configuration found in iCloud* lists the server names, *Restore* brings the profiles from iCloud complete with their credentials, then the device registers itself on every gateway (one status line per server: registered, waiting for the credentials — only for a profile saved by a version older than 1.5.3 —, error). Otherwise the step offers *Enable iCloud sync*. It is one backup shared by iPhone, iPad, Vision Pro, Mac and Apple TV (profiles and credentials in your iCloud). Skipped it? Settings › iCloud has the same switch and restore button.
- **Notifications**: *Allow notifications* asks the system permission once. Unraid Drive then notifies you when a gateway stops answering (and when it is back) and when a file could not be uploaded or downloaded by the Files app or the Finder. There are no switches in the app: Settings › *Notifications ›* opens the system page where you decide what to allow.
