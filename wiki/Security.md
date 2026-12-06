# Security notes

## Threat model in one paragraph

The only thing exposed to the Internet is the gateway (through Cloudflare or your reverse proxy). Everything it can do is bounded by two things you control: **which shares are mounted** into the container, and **a valid Unraid API key**. The Unraid web interface, SSH and SMB are never exposed.

## What protects you

- **API key required for everything.** No endpoint except `/healthz` and the login answers without a key or session token. The key is validated by Unraid itself.
- **Brute-force protection.** 5 failed logins lock the client IP for 15 minutes.
- **Sessions are short-lived and in memory.** A restart of the container invalidates all of them.
- **Path confinement.** Every path is resolved inside `/data`; `..` and symlinks escaping the root are rejected. Shares (mount points) cannot be renamed, moved, replaced or deleted through the API, and nothing can be created at root level.
- **Unprivileged container.** It runs as `nobody:users` (99:100), so files it creates have the same ownership as files created over SMB, and it cannot touch anything not mounted.
- **TLS end to end.** Cloudflare (or your proxy) terminates HTTPS; between Cloudflare and your NAS the tunnel is encrypted. Inside your LAN the hop from cloudflared to the gateway is plain HTTP on the same host.
- **Optional Cloudflare Access.** With a service token, requests without the token never even reach your home.
- **Credentials (1.5.6+).** On the device the API key, the Cloudflare token and the optional Unraid login are in the Keychain (this device only, after first unlock, shared with the app's extensions); the app group keeps the profiles without them. With iCloud sync on they travel only **encrypted by the app**: iCloud Drive › Unraid Drive › `configuration.unraiddrive` and the same blob in iCloud key-value storage for Apple TV, sealed with AES-GCM under a key derived with PBKDF2-SHA256 (200,000 rounds, random salt) from a random 90-bit configuration password kept in iCloud Keychain (end-to-end encrypted). From 1.5.3 to 1.5.5 they sat in clear in the app group and in iCloud key-value storage (encrypted by Apple, end-to-end only with Advanced Data Protection); 1.5.6 moves them and deletes the old copies. They never go into the diagnostics or the log.
- **Apple TV pairing (1.5.6+).** 8-character code (40 bits), key name and key both derived with PBKDF2 (random salt for the key), blob deleted by the TV once read and refused after 15 minutes. Up to 1.5.5 the 6-digit code was part of the key name, so the blob could be decrypted by anyone reading the key-value store.
- **Shortcuts (1.5.6+).** *Upload file*, *Get file* and *List folder* run only with the device unlocked.

## Per-user access

With an Unraid username and password in the app, the gateway opens a real SMB2 session to Unraid to verify them (Samba is the authority; the gateway keeps only the resulting permission map for the session) and enforces Unraid's per-share security on every request. Without a user, access is whatever the container mounts allow; `USER_AUTH=required` on the gateway removes that option.

## Good practice

1. Use a **VIEWER** key unless you need more.
2. One key **per device**, named after it; revoke it if the device is lost.
3. Map **only the shares you need**; mark libraries **Read Only**.
4. Never map `appdata`, `system`, `domains`, `isos` or Time Machine shares.
5. Keep the container on `latest` and let Unraid update it.
6. Enable **Cloudflare Access** if you want an additional gate.
7. Do not expose the Unraid WebGUI, SSH or SMB to the Internet to "make it easier".

## What the app does *not* collect

Nothing. There is no analytics, no crash reporting service, no account, no server operated by the developer. The app talks only to the URL you enter.
