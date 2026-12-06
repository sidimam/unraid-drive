import Foundation
import UnraidGatewayKit

/// The server configuration as a file in the user's iCloud Drive
/// (`iCloud Drive › Unraid Drive › configuration.unraiddrive`), next to the Key-Value Store copy.
///
/// Why a file: it survives every reinstall and any device and is versioned by iCloud. Since 1.5.6 it
/// is **encrypted** (`ConfigVault`, AES-GCM with a key derived from the configuration password kept
/// in iCloud Keychain) and holds the profiles **with** their credentials: the only place iCloud
/// stores them, always as ciphertext. Until 1.5.5 it was the readable `servers.json` without
/// credentials (read once more for migration, then deleted) and the credentials sat in clear in the
/// Key-Value Store.
///
/// The container is `iCloud.com.sdimambro.unraid-drive`; when the account has iCloud Drive off, or
/// the build was signed without the container, `url` is nil and everything here is a no-op that
/// says so in the log. tvOS has no iCloud Drive documents and keeps using the Key-Value Store.
actor CloudDocumentsStore {
    static let shared = CloudDocumentsStore()
    static let containerID = "iCloud.com.sdimambro.unraid-drive"
    static let fileName = "configuration.unraiddrive"
    /// The readable file written until 1.5.5 (no credentials): read for migration, then removed.
    static let legacyFileName = "servers.json"

    /// The legacy readable file.
    struct Snapshot: Codable {
        var schema: Int = 1
        var updatedAt: Date
        var updatedBy: String
        var servers: [ServerConfig]
    }

    /// What reading the file gave.
    enum ReadResult: Sendable {
        /// Nothing saved yet (or iCloud Drive unavailable).
        case none
        /// Opened with the password: profiles with credentials.
        case opened(ConfigVault.Payload)
        /// The encrypted file is there but there is no password on this device, or it does not open it.
        case locked(wrongPassword: Bool)
        /// Only the legacy readable servers.json (profiles without credentials).
        case legacy([ServerConfig])
    }

    /// How servers.json is reached.
    /// - `container`: the app's own iCloud Drive container (App Store / TestFlight / development builds).
    /// - `syncedFolder`: the Developer ID (Homebrew) build on the Mac. Apple grants iCloud Drive containers
    ///   only to App Store apps, so `url(forUbiquityContainerIdentifier:)` is nil there; iCloud Drive still
    ///   syncs the container written by the other devices to `~/Library/Mobile Documents/iCloud~com~sdimambro~unraid-drive`,
    ///   and that build reads and writes the folder directly (sandbox exception in UnraidDrive-macOS-DeveloperID.entitlements).
    ///   The folder exists only after another device has saved the list once.
    /// - `unavailable`: iCloud Drive off, or nothing to fall back to.
    enum Mode: Sendable { case container, syncedFolder, unavailable }
    private(set) var mode: Mode = .unavailable
    private var ubiquityDocs: URL??
    private var warned = false

    /// `…/Documents/servers.json`, or nil when iCloud Drive is not available.
    func fileURL() -> URL? {
        if ubiquityDocs == nil {
            // `url(forUbiquityContainerIdentifier:)` may take a moment the first time: this actor is
            // never called from the main thread synchronously. The answer does not change while the app runs.
            ubiquityDocs = .some(FileManager.default.url(forUbiquityContainerIdentifier: Self.containerID)?.appendingPathComponent("Documents", isDirectory: true))
        }
        if case .some(.some(let docs)) = ubiquityDocs {
            mode = .container
            return file(in: docs)
        }
        #if os(macOS)
        // Re-checked every time: the synced folder appears as soon as iCloud Drive brings it down.
        if let folder = Self.syncedContainerFolder() {
            if mode != .syncedFolder { Diag.info("icloud-drive", "container not granted to this build; using the folder synced by iCloud Drive: \(folder.path)") }
            mode = .syncedFolder
            return file(in: folder.appendingPathComponent("Documents", isDirectory: true))
        }
        #endif
        mode = .unavailable
        if !warned {
            warned = true
            Diag.warning("icloud-drive", "container \(Self.containerID) not available (iCloud Drive off, or this build is not granted a container: Developer ID builds get one only after another device saved servers.json)")
        }
        return nil
    }

    private func file(in docs: URL) -> URL {
        if !FileManager.default.fileExists(atPath: docs.path) {
            try? FileManager.default.createDirectory(at: docs, withIntermediateDirectories: true)
        }
        return docs.appendingPathComponent(Self.fileName)
    }

    #if os(macOS)
    /// `~/Library/Mobile Documents/iCloud~com~sdimambro~unraid-drive` (the real home, not the sandbox
    /// container) when iCloud Drive has already synced it to this Mac.
    nonisolated static func syncedContainerFolder() -> URL? {
        guard let pw = getpwuid(getuid()), let home = pw.pointee.pw_dir.map({ String(cString: $0) }) else { return nil }
        let folder = URL(fileURLWithPath: home).appendingPathComponent("Library/Mobile Documents/" + Self.containerID.replacingOccurrences(of: ".", with: "~"), isDirectory: true)
        var isDir: ObjCBool = false
        return FileManager.default.fileExists(atPath: folder.path, isDirectory: &isDir) && isDir.boolValue ? folder : nil
    }
    #endif

    var isAvailable: Bool { fileURL() != nil }

    /// Writes the profiles with their credentials, sealed with the password, atomically through file
    /// coordination; removes the legacy readable servers.json. Returns the sealed blob (also kept in
    /// the Key-Value Store for Apple TV).
    @discardableResult
    func write(_ servers: [ServerConfig], password: String) throws -> Data {
        let payload = ConfigVault.Payload(updatedBy: GatewayClient.clientDescription, servers: servers)
        let data = try ConfigVault.seal(payload, password: password)
        guard let url = fileURL() else { return data }
        try coordinatedWrite(data, to: url)
        Diag.info("icloud-drive", "\(Self.fileName) written, encrypted (\(servers.count) profile(s), \(data.count) B)")
        removeLegacy(next: url)
        return data
    }

    private func coordinatedWrite(_ data: Data, to url: URL) throws {
        var coordError: NSError?
        var writeError: Error?
        NSFileCoordinator(filePresenter: nil).coordinate(writingItemAt: url, options: .forReplacing, error: &coordError) { u in
            do { try data.write(to: u, options: .atomic) } catch { writeError = error }
        }
        if let e = coordError ?? (writeError as NSError?) { Diag.error("icloud-drive", "write \(url.lastPathComponent)", e); throw e }
    }

    private func removeLegacy(next url: URL) {
        let legacy = url.deletingLastPathComponent().appendingPathComponent(Self.legacyFileName)
        guard FileManager.default.fileExists(atPath: legacy.path) else { return }
        var coordError: NSError?
        NSFileCoordinator(filePresenter: nil).coordinate(writingItemAt: legacy, options: .forDeleting, error: &coordError) { u in
            try? FileManager.default.removeItem(at: u)
        }
        Diag.info("icloud-drive", "readable \(Self.legacyFileName) removed: the configuration is now encrypted")
    }

    /// Reads the encrypted file (or, before the first 1.5.6 write, the legacy servers.json); a
    /// not-yet-downloaded item is fetched first (coordinated reads wait for it).
    func read(password: String?) -> ReadResult {
        guard let url = fileURL() else { return .none }
        if let data = coordinatedRead(url) {
            guard let password else { return .locked(wrongPassword: false) }
            do {
                let p = try ConfigVault.open(data, password: password)
                Diag.debug("icloud-drive", "\(Self.fileName) opened: \(p.servers.count) profile(s), updated \(p.updatedAt.formatted(.iso8601)) by \(p.updatedBy)")
                return .opened(p)
            } catch {
                Diag.warning("icloud-drive", "\(Self.fileName): \(error.localizedDescription)")
                return .locked(wrongPassword: true)
            }
        }
        let legacy = url.deletingLastPathComponent().appendingPathComponent(Self.legacyFileName)
        if let data = coordinatedRead(legacy) {
            let dec = JSONDecoder(); dec.dateDecodingStrategy = .iso8601
            if let snap = try? dec.decode(Snapshot.self, from: data) {
                Diag.debug("icloud-drive", "legacy \(Self.legacyFileName) read: \(snap.servers.count) server(s)")
                return .legacy(snap.servers.map(\.withoutSecrets))
            }
        }
        return .none
    }

    /// The raw bytes of a file in the container, downloading a placeholder first; nil when absent.
    private func coordinatedRead(_ url: URL) -> Data? {
        let fm = FileManager.default
        if !fm.fileExists(atPath: url.path) {
            let placeholder = url.deletingLastPathComponent().appendingPathComponent(".\(url.lastPathComponent).icloud")
            guard fm.fileExists(atPath: placeholder.path) else { return nil }
            try? fm.startDownloadingUbiquitousItem(at: url)
        }
        var coordError: NSError?
        var result: Data?
        NSFileCoordinator(filePresenter: nil).coordinate(readingItemAt: url, options: [], error: &coordError) { u in
            result = try? Data(contentsOf: u)
        }
        if let coordError { Diag.error("icloud-drive", "read \(url.lastPathComponent)", coordError); return nil }
        return result
    }

    /// Deletes the file (explicit user request only).
    func remove() {
        guard let url = fileURL() else { return }
        var coordError: NSError?
        NSFileCoordinator(filePresenter: nil).coordinate(writingItemAt: url, options: .forDeleting, error: &coordError) { u in
            try? FileManager.default.removeItem(at: u)
        }
        removeLegacy(next: url)
        Diag.info("icloud-drive", "\(Self.fileName) removed from iCloud Drive")
    }

    /// Last modification of the file, for the Settings row.
    func modificationDate() -> Date? {
        guard let url = fileURL(), let attrs = try? FileManager.default.attributesOfItem(atPath: url.path) else { return nil }
        return attrs[.modificationDate] as? Date
    }
}

/// Tells `CloudSync` when the configuration file changes in iCloud (another device wrote it).
@MainActor
final class CloudDocumentsWatcher {
    private let query = NSMetadataQuery()
    private var observers: [NSObjectProtocol] = []
    private let onChange: () -> Void

    init(onChange: @escaping () -> Void) {
        self.onChange = onChange
        query.searchScopes = [NSMetadataQueryUbiquitousDocumentsScope]
        query.predicate = NSPredicate(format: "%K == %@ OR %K == %@", NSMetadataItemFSNameKey, CloudDocumentsStore.fileName, NSMetadataItemFSNameKey, CloudDocumentsStore.legacyFileName)
        for name in [NSNotification.Name.NSMetadataQueryDidFinishGathering, .NSMetadataQueryDidUpdate] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: query, queue: .main) { [weak self] _ in
                self?.query.disableUpdates()
                self?.onChange()
                self?.query.enableUpdates()
            })
        }
        query.start()
    }

    deinit { query.stop() }
}

#if os(macOS)
/// Watches the synced iCloud Drive folder of the Developer ID build (outside the ubiquity scope,
/// `NSMetadataQuery` sees nothing there): a change in the Documents folder triggers a re-read.
@MainActor
final class FolderWatcher {
    private var source: DispatchSourceFileSystemObject?
    private var pending: DispatchWorkItem?

    init?(directory: URL, onChange: @escaping () -> Void) {
        let fd = open(directory.path, O_EVTONLY)
        guard fd >= 0 else { return nil }
        let src = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: [.write, .extend, .attrib, .rename, .delete], queue: .main)
        src.setEventHandler { [weak self] in
            self?.pending?.cancel()
            let work = DispatchWorkItem { onChange() }
            self?.pending = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: work)   // iCloud writes arrive in bursts
        }
        src.setCancelHandler { close(fd) }
        src.resume()
        source = src
    }

    deinit { source?.cancel() }
}
#endif
