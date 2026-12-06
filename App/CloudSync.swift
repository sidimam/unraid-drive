import Foundation
import FileProvider
import UnraidGatewayKit

/// Optional iCloud synchronisation of the app configuration.
///
/// The profile is self-contained: name, URL, mode, shares **and** credentials travel together, so a
/// profile restored on a new or reinstalled device works right away. Since 1.5.6 (security audit of
/// 5 Dec 2026) the credentials reach iCloud **only encrypted**:
/// - iCloud Drive › Unraid Drive › `configuration.unraiddrive`: the profiles with their credentials,
///   sealed by `ConfigVault` with the configuration password;
/// - iCloud Key-Value Storage: `servers.v1` (the profiles **without** credentials, for quick change
///   notifications) and `config.vault.v1` (the same sealed blob, for Apple TV, which has no iCloud Drive);
///   `credentials.v1`, written in clear by 1.5.3–1.5.5, is removed at every push;
/// - iCloud Keychain: the configuration password (`ConfigPassword`), end-to-end encrypted. The first
///   device generates it; the others find it there, or the user types it (Settings › iCloud).
/// Nothing leaves the device while the switch is off. The demo server is never synced.
@MainActor
final class CloudSync: ObservableObject {
    static let enabledKey = "icloudSync.enabled"
    private static let kvsKey = CloudKeys.servers
    private static let credentialsKey = CloudKeys.credentials
    private static let vaultKey = CloudKeys.vault

    /// State of the configuration password on this device, for Settings › iCloud.
    enum PasswordState: Equatable { case ready, missing, wrong, notNeeded }
    @Published private(set) var passwordState: PasswordState = .notNeeded
    private let password = ConfigPassword()

    @Published private(set) var enabled: Bool
    @Published private(set) var remoteServerCount: Int = 0
    @Published private(set) var lastSync: Date?
    @Published var lastError: String?
    /// State of `iCloud Drive › Unraid Drive › servers.json` for the Settings row.
    @Published private(set) var documentAvailable = false
    @Published private(set) var documentDate: Date?
    /// Container, synced folder (Developer ID build) or unavailable — the Settings row explains each.
    @Published private(set) var documentMode: CloudDocumentsStore.Mode = .unavailable

    private let kvs = NSUbiquitousKeyValueStore.default
    private let store = ServerStore()
    private var observer: NSObjectProtocol?
    private var docWatcher: CloudDocumentsWatcher?
    #if os(macOS)
    private var folderWatcher: FolderWatcher?
    #endif
    /// The last profiles opened from the encrypted file (or the legacy servers.json), merged with the
    /// Key-Value Store copy.
    private var documentServers: [ServerConfig] = []
    /// The profiles opened from the sealed blob in the Key-Value Store.
    private var vaultServers: [ServerConfig] = []
    /// Called after a pull changed the local list (the model re-registers File Provider domains).
    var onRemoteChange: (() async -> Void)?

    init() {
        // Build 37: on by default for a new install — the configuration must always be recoverable
        // (servers.json in iCloud Drive + Key-Value Store, secrets in iCloud Keychain). The user can
        // still switch it off; the choice, once made, is kept.
        if AppGroup.defaults.object(forKey: Self.enabledKey) == nil { AppGroup.defaults.set(true, forKey: Self.enabledKey) }
        enabled = AppGroup.defaults.bool(forKey: Self.enabledKey)
        observer = NotificationCenter.default.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification, object: kvs, queue: .main) { [weak self] _ in
            Task { @MainActor in await self?.handleExternalChange() }
        }
        kvs.synchronize()
        refreshRemoteCount()
        Task { await refreshDocument() }
        docWatcher = CloudDocumentsWatcher { [weak self] in Task { @MainActor in await self?.handleDocumentChange() } }
    }

    /// Servers currently stored in iCloud: the union of the Key-Value Store copy and servers.json,
    /// newest `modifiedAt` per id (either may be from another device or a previous install), each
    /// completed with the newest credentials found in either Key-Value Store key.
    var remoteServers: [ServerConfig] {
        var byID: [String: ServerConfig] = [:]
        let kvsList = kvs.data(forKey: Self.kvsKey).map(ServerStore.decode) ?? []
        for s in kvsList { byID[s.id] = s }
        for s in documentServers + vaultServers {
            if let e = byID[s.id], e.modifiedAt >= s.modifiedAt { byID[s.id] = e.mergingSecrets(from: s); continue }
            byID[s.id] = byID[s.id].map { s.mergingSecrets(from: $0) } ?? s
        }
        // Credentials written in clear by 1.5.3–1.5.5 on another device: still merged (they help a
        // device still on an old version hand over), removed from iCloud by the next push.
        let creds = kvs.data(forKey: Self.credentialsKey).map(ProfileCredentials.decode) ?? [:]
        for (id, c) in creds { if let s = byID[id] { byID[id] = s.applying(c) } }
        return byID.values.sorted { $0.createdAt < $1.createdAt }
    }

    private func refreshRemoteCount() { remoteServerCount = remoteServers.count }

    /// Re-reads the encrypted configuration from iCloud Drive (off the main thread) and from the
    /// Key-Value Store, and updates the published state.
    func refreshDocument() async {
        let store = CloudDocumentsStore.shared
        let pw = password.get()
        let result = await store.read(password: pw)
        documentAvailable = await store.isAvailable
        documentDate = await store.modificationDate()
        documentMode = await store.mode
        var locked: Bool? = nil
        switch result {
        case .opened(let p): documentServers = p.servers.filter { !$0.isDemo }; locked = false
        case .legacy(let list): documentServers = list.filter { !$0.isDemo }
        case .locked(let wrong): documentServers = []; locked = true; if wrong { passwordState = .wrong }
        case .none: documentServers = []
        }
        // The sealed copy in the Key-Value Store (the only one Apple TV sees).
        vaultServers = []
        if let blob = kvs.data(forKey: Self.vaultKey) {
            if let pw, let p = try? ConfigVault.open(blob, password: pw) { vaultServers = p.servers.filter { !$0.isDemo }; locked = locked ?? false }
            else { locked = true }
        }
        switch (locked, pw) {
        case (true?, nil): passwordState = .missing
        case (true?, _?): if passwordState != .wrong { passwordState = vaultServers.isEmpty && documentServers.isEmpty ? .wrong : .ready }
        case (_, _?): passwordState = .ready
        case (_, nil): passwordState = .notNeeded
        }
        refreshRemoteCount()
        #if os(macOS)
        if documentMode == .syncedFolder, folderWatcher == nil, let url = await store.fileURL() {
            folderWatcher = FolderWatcher(directory: url.deletingLastPathComponent()) { [weak self] in Task { @MainActor in await self?.handleDocumentChange() } }
        }
        #endif
    }

    private func handleDocumentChange() async {
        await refreshDocument()
        Diag.debug("icloud-drive", "servers.json changed in iCloud: \(documentServers.count) server(s)")
        guard enabled else { return }
        await pull()
    }

    // MARK: Switch

    func setEnabled(_ on: Bool) async {
        lastError = nil
        AppGroup.defaults.set(on, forKey: Self.enabledKey)
        enabled = on
        Diag.info("icloud", "sync \(on ? "enabled" : "disabled") by the user")
        if on {
            await pull()
            push()
        }
        // Turning sync off keeps the copy already in iCloud: it is the restore point of the other
        // devices and of the next reinstall. `removeCloudCopy()` deletes it on explicit request.
    }

    /// Deletes the profiles (and their credentials) from iCloud Key-Value Storage and servers.json.
    func removeCloudCopy() {
        kvs.removeObject(forKey: Self.kvsKey)
        kvs.removeObject(forKey: Self.credentialsKey)
        kvs.removeObject(forKey: Self.vaultKey)
        password.remove()
        passwordState = .notNeeded
        kvs.synchronize()
        documentServers = []
        refreshRemoteCount()
        Diag.info("icloud", "server list removed from iCloud by the user")
        Task { [weak self] in await CloudDocumentsStore.shared.remove(); await self?.refreshDocument() }
    }

    // MARK: Push / pull

    /// Mirrors the local list to iCloud (no-op when disabled).
    func push() {
        guard enabled else { return }
        let servers = store.all().filter { !$0.isDemo }
        // Never replace a populated cloud list with an empty one: an install that has not restored
        // yet (or a debug build without servers) must not erase everybody else's restore point.
        if servers.isEmpty, remoteServerCount > 0 {
            Diag.warning("icloud", "push skipped: local list empty while iCloud holds \(remoteServerCount) server(s)")
            return
        }
        // The Key-Value Store gets the profiles without credentials, and never again the clear
        // credentials of 1.5.3–1.5.5 (`credentials.v1`).
        if let data = ServerStore.encode(servers.map(\.withoutSecrets)) {
            kvs.set(data, forKey: Self.kvsKey)
            kvs.removeObject(forKey: Self.credentialsKey)
            kvs.synchronize()
            lastSync = Date()
            refreshRemoteCount()
        }
        // The credentials travel only inside the encrypted configuration. The state of the copy in
        // iCloud is read first: a new password is generated only when there is no encrypted copy.
        Task { [weak self] in
            guard let self else { return }
            await self.refreshDocument()
            guard let pw = self.configurationPassword() else {
                Diag.warning("vault", "configuration not saved to iCloud: an encrypted copy exists and this device does not have its password yet")
                return
            }
            // A profile this device has without credentials (still arriving) must not erase those
            // another device saved in the encrypted copy.
            let remote = self.remoteServers
            let sealed = servers.map { s in remote.first { $0.id == s.id }.map { s.mergingSecrets(from: $0) } ?? s }
            do {
                let blob = try await CloudDocumentsStore.shared.write(sealed, password: pw)
                await MainActor.run {
                    self.kvs.set(blob, forKey: Self.vaultKey); self.kvs.synchronize()
                    Diag.debug("icloud", "pushed \(servers.count) profile(s), \(servers.filter(\.hasCredentials).count) with credentials, encrypted")
                }
            } catch { await MainActor.run { self.lastError = "iCloud Drive: \(error.localizedDescription)" } }
            await self.refreshDocument()
        }
    }

    // MARK: Configuration password (1.5.6)

    /// The password to seal the configuration with: the one in iCloud Keychain; when there is none,
    /// a new one — but only if iCloud holds no encrypted copy this device cannot open (it would
    /// lock the other devices out). Nil means "wait for iCloud Keychain, or for the user to type it".
    private func configurationPassword() -> String? {
        if let pw = password.get() { return pw }
        guard passwordState == .notNeeded, kvs.data(forKey: Self.vaultKey) == nil else { return nil }
        let pw = ConfigVault.generatePassword()
        do { try password.set(pw) } catch { Diag.error("vault", "cannot store the configuration password", error); return nil }
        Diag.info("vault", "new configuration password generated and stored in iCloud Keychain")
        passwordState = .ready
        return pw
    }

    /// The password, for Settings (shown after the device owner authenticates).
    func revealPassword() -> String? { password.get() }

    /// The user typed the password (read in Passwords or Settings on another device): accepted only
    /// if it opens the copy in iCloud; then stored in iCloud Keychain and the configuration merged.
    func enterPassword(_ typed: String) async -> Bool {
        let candidate = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !candidate.isEmpty else { return false }
        var opens = false
        if let blob = kvs.data(forKey: Self.vaultKey), (try? ConfigVault.open(blob, password: candidate)) != nil { opens = true }
        if !opens, case .opened = await CloudDocumentsStore.shared.read(password: candidate) { opens = true }
        guard opens else { Diag.warning("vault", "typed configuration password does not open the iCloud copy"); return false }
        do { try password.set(candidate) } catch { return false }
        passwordState = .ready
        Diag.info("vault", "configuration password entered by the user")
        await pull()
        push()
        return true
    }

    /// Merges the iCloud list into the local one: unknown ids are added, known ids take the
    /// newer `modifiedAt`; the credentials go their own way (newest set wins, a copy without
    /// credentials never erases them). Returns true when the local list changed.
    @discardableResult
    func pull() async -> Bool {
        await refreshDocument()
        let remote = remoteServers
        guard !remote.isEmpty else { return false }
        var local = store.all()
        var changed = false
        for r in remote where !r.isDemo {
            if let i = local.firstIndex(where: { $0.id == r.id }) {
                let merged = r.modifiedAt > local[i].modifiedAt ? r.mergingSecrets(from: local[i]) : local[i].mergingSecrets(from: r)
                if merged != local[i] {
                    if merged.apiKey != local[i].apiKey || merged.secretsModifiedAt != local[i].secretsModifiedAt { Diag.info("icloud", "\(merged.name): credentials updated from iCloud") }
                    local[i] = merged; changed = true
                }
            } else {
                local.append(r); changed = true
            }
        }
        if changed {
            store.save(local.sorted { $0.createdAt < $1.createdAt })
            lastSync = Date()
            Diag.info("icloud", "pulled \(remote.count) server(s) from iCloud, local list changed")
            await onRemoteChange?()
        }
        refreshRemoteCount()
        return changed
    }

    /// Explicit restore, offered when iCloud has servers and the device has none (fresh install).
    func restoreFromCloud() async {
        AppGroup.defaults.set(true, forKey: Self.enabledKey)
        enabled = true
        Diag.info("icloud", "restore requested (\(remoteServerCount) server(s) in iCloud)")
        await pull()
        let list = store.all().filter { !$0.isDemo }
        Diag.info("icloud", "restored \(list.count) profile(s), \(list.filter(\.hasCredentials).count) with credentials")
    }

    private func handleExternalChange() async {
        refreshRemoteCount()
        // A fresh install may only now learn the id iCloud remembers for this hardware.
        DeviceIdentity.reconcileWithCloud()
        Diag.debug("icloud", "external change: \(remoteServerCount) server(s) in iCloud, sync \(enabled ? "on" : "off")")
        guard enabled else { return }
        await pull()
    }

    /// True when a restore should be suggested: nothing local, something in iCloud.
    func shouldOfferRestore(localServers: [ServerConfig]) -> Bool {
        localServers.filter { !$0.isDemo }.isEmpty && remoteServerCount > 0
    }
}
