#if os(macOS)
import SwiftUI
import AppKit
import FileProvider
import ServiceManagement
import UnraidGatewayKit

// MARK: - Location state

/// State of a server's Finder location as seen by the system.
enum LocationState: Equatable {
    case active, paused, disabled, disconnected, missing, needsCredentials

    var label: LocalizedStringKey {
        switch self {
        case .active: return "Up to date"
        case .paused: return "Sync paused"
        case .disabled: return "Disabled in System Settings"
        case .disconnected: return "Disconnected from the server"
        case .missing: return "Location not registered"
        case .needsCredentials: return "Credentials missing on this Mac"
        }
    }
    var symbol: String {
        switch self {
        case .active: return "checkmark.icloud.fill"
        case .paused: return "pause.circle.fill"
        case .disabled: return "exclamationmark.triangle.fill"
        case .disconnected: return "bolt.horizontal.icloud"
        case .missing: return "questionmark.circle"
        case .needsCredentials: return "key.fill"
        }
    }
    var color: Color {
        switch self {
        case .active: return .green
        case .paused: return .secondary
        case .disabled, .disconnected: return .orange
        case .missing: return .secondary
        case .needsCredentials: return .orange
        }
    }
}

/// "Menu bar only": hide the Dock icon and live as an accessory app, like the other cloud drives.
enum DockPolicy {
    static let key = "menuBarOnly"
    static var menuBarOnly: Bool { AppGroup.defaults.bool(forKey: key) }
    static func apply() {
        NSApplication.shared.setActivationPolicy(menuBarOnly ? .accessory : .regular)
    }
}

/// "Start minimized": launch without the main window — only the menu bar icon (with "menu bar
/// only") or the menu bar icon plus the Dock icon. Always on when macOS launched the app as a
/// login item. The window comes back from the menu bar panel ("Open Unraid Drive") or the Dock.
/// A first launch (nothing configured yet) or a new build (walkthrough due) always shows the window.
/// Build 37: the Mac app registers itself as a **login item** (System Settings › General › Login
/// Items & Extensions) the first time it runs, so the menu bar panel and the Finder locations are
/// there after every login without the user having to think about it. The switch stays in the
/// app's Preferences and in the menu bar panel, and the system's own toggle wins: unregistering
/// there is respected (the app only registers once, and never re-registers after the user opted out).
enum LoginItem {
    static let offeredKey = "loginItem.registeredOnce"
    static var isEnabled: Bool { SMAppService.mainApp.status == .enabled }

    static func registerOnFirstLaunch() {
        guard !AppGroup.defaults.bool(forKey: offeredKey) else { return }
        AppGroup.defaults.set(true, forKey: offeredKey)
        // Debug builds run from Xcode / build folders must not become login items.
        guard Bundle.main.bundleURL.path.hasPrefix("/Applications/") else { return }
        switch SMAppService.mainApp.status {
        case .notRegistered, .notFound:
            do { try SMAppService.mainApp.register(); Diag.info("app", "registered as a login item") }
            catch { Diag.error("app", "login item registration", error) }
        default: break
        }
    }

    static func set(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            Diag.info("app", "login item \(on ? "enabled" : "disabled") by the user")
        } catch { Diag.error("app", "login item change", error) }
    }
}

enum LaunchPolicy {
    static let key = "startMinimized"
    static var startMinimized: Bool { AppGroup.defaults.bool(forKey: key) }
    /// Decided once per process, at launch.
    static var hideWindowAtLaunch = false

    static func decideAtLaunch(hasServers: Bool) {
        hideWindowAtLaunch = (startMinimized || launchedAsLoginItem) && hasServers && !WalkthroughView.shouldShow
        #if DEBUG
        if CommandLine.arguments.contains("-startMinimized") { hideWindowAtLaunch = true }   // test hook: exercise the closing path
        #endif
    }
    static var launchedAsLoginItem: Bool {
        guard let ev = NSAppleEventManager.shared().currentAppleEvent, ev.eventID == kAEOpenApplication else { return false }
        return ev.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem
    }
    /// The main windows hidden at launch, kept so that a reopen (Dock icon, `open`) can show them again.
    private static var hidden: [NSWindow] = []

    /// Hides the main windows the system opened at launch (macOS 14: the scene cannot be suppressed).
    @discardableResult static func hideMainWindows() -> Int {
        var n = 0
        for w in NSApp.windows where w.isVisible && w.styleMask.contains(.titled) && w.level == .normal && !(w is NSPanel) {
            let id = w.identifier?.rawValue ?? ""
            if id.contains("about") || id.contains("storage") || id.contains("activity") || id.contains("Settings") { continue }
            w.orderOut(nil); hidden.append(w); n += 1
        }
        return n
    }
    /// SwiftUI opens the WindowGroup shortly after `applicationDidFinishLaunching`: watch for it for a
    /// few seconds and hide it as soon as it shows up.
    static func hideLaunchWindow() {
        var ticks = 0
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { t in
            ticks += 1
            hideMainWindows()
            if ticks > 40 { t.invalidate(); hideWindowAtLaunch = false }
        }
    }
    /// Brings the main window back (Dock icon click, reopen event, "Open Unraid Drive" in the panel).
    /// Returns false when there was nothing hidden to show.
    @discardableResult static func showMainWindow() -> Bool {
        hideWindowAtLaunch = false
        let ws = hidden.filter { !$0.isVisible }; hidden.removeAll()
        guard let w = ws.last ?? NSApp.windows.first(where: { ($0.identifier?.rawValue ?? "").hasPrefix("main") }) else { return false }
        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        return true
    }
}

final class MacAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        LaunchPolicy.decideAtLaunch(hasServers: !ServerStore().all().filter { !$0.isDemo }.isEmpty)
        if LaunchPolicy.hideWindowAtLaunch { LaunchPolicy.hideLaunchWindow() }
        LoginItem.registerOnFirstLaunch()
    }
    /// Dock icon clicked (or a reopen event) with no window: show the one hidden at launch; if there
    /// is none, let SwiftUI recreate the main WindowGroup window.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if flag { return true }
        return !LaunchPolicy.showMainWindow()
    }
}

extension FileProviderDomains {
    static let pausedKey = "fp.paused"
    static var paused: Bool {
        get { AppGroup.defaults.bool(forKey: pausedKey) }
        set { AppGroup.defaults.set(newValue, forKey: pausedKey) }
    }

    /// Whether the user has enabled the location (System Settings › General › Login Items & Extensions › File Providers).
    static func states() async -> [String: LocationState] {
        guard let domains = try? await NSFileProviderManager.domains() else { return [:] }
        var out: [String: LocationState] = [:]
        for d in domains {
            out[d.identifier.rawValue] = !d.userEnabled ? .disabled : (d.isDisconnected ? (paused ? .paused : .disconnected) : .active)
        }
        return out
    }

    /// Pause = disconnect every location (Finder shows them greyed out); resume reconnects.
    static func setPaused(_ on: Bool, servers: [ServerConfig]) async {
        paused = on
        for s in servers {
            guard let mgr = NSFileProviderManager(for: domain(for: s)) else { continue }
            if on { try? await mgr.disconnect(reason: String(localized: "Paused from the menu bar"), options: [.temporary]) }
            else { try? await mgr.reconnect() }
        }
    }

    /// Opens the System Settings pane where File Provider extensions are enabled.
    static func openSystemSettings() {
        let candidates = [
            "x-apple.systempreferences:com.apple.LoginItems-Settings.extension?extensionPointIdentifier=com.apple.fileprovider-nonui",
            "x-apple.systempreferences:com.apple.ExtensionsPreferences?extensionPointIdentifier=com.apple.fileprovider-nonui",
        ]
        for c in candidates { if let url = URL(string: c), NSWorkspace.shared.open(url) { return } }
    }

    /// Shows the location in the Finder. `NSWorkspace.open` needs file access the sandbox may not
    /// grant, so fall back to asking the Finder itself to open a window rooted at the folder.
    static func revealInFinder(_ server: ServerConfig) async {
        guard let url = await filesAppURL(server) else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        if !NSWorkspace.shared.open(url) {
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: url.path)
        }
    }
}

// MARK: - Activity feed (app side)

/// Reads the shared activity log and refreshes when the extension appends to it.
@MainActor
final class ActivityFeed: ObservableObject {
    @Published private(set) var events: [ActivityEvent] = []
    private var observer: UnsafeMutableRawPointer?

    init() {
        reload()
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        observer = Unmanaged.passUnretained(self).toOpaque()
        CFNotificationCenterAddObserver(center, observer, { _, observer, _, _, _ in
            guard let observer else { return }
            let feed = Unmanaged<ActivityFeed>.fromOpaque(observer).takeUnretainedValue()
            Task { @MainActor in feed.reload() }
        }, ActivityLog.notificationName as CFString, nil, .deliverImmediately)
    }
    deinit { if let observer { CFNotificationCenterRemoveEveryObserver(CFNotificationCenterGetDarwinNotifyCenter(), observer) } }

    func reload() {
        events = ActivityLog.recent()
        Task { await ActivityAlerts.process { id in ServerStore().server(id: id)?.name } }
    }
    func clear() { ActivityLog.clear(); reload() }
    var errors: [ActivityEvent] { events.filter(\.failed) }
}

extension ActivityEvent {
    var symbol: String {
        if failed { return "exclamationmark.circle.fill" }
        switch kind {
        case .download: return "arrow.down.circle"
        case .upload, .create: return "arrow.up.circle"
        case .folder: return "folder.badge.plus"
        case .move: return "arrow.turn.up.right"
        case .delete: return "trash"
        }
    }
    var subtitle: LocalizedStringKey {
        if let error { return "Failed: \(error)" }
        switch kind {
        case .download: return "Downloaded"
        case .upload: return "Uploaded"
        case .create: return "Created"
        case .folder: return "Folder created"
        case .move: return "Moved or renamed"
        case .delete: return "Deleted"
        }
    }
}

// MARK: - Menu bar panel

/// 1.5.9: the panel behind the menu bar icon, laid out like the system's own menu bar extras
/// (Control Center modules): the app and a one-line status with the health dot (click: the full
/// Status page), one large tile per server that opens its folder in the Finder, a card only when
/// something needs attention, the folder syncs when there are any. The activity list moved to its
/// own window (gear › Activity…).
struct MenuBarPanel: View {
    @EnvironmentObject private var model: ServersModel
    @EnvironmentObject private var feed: ActivityFeed
    @ObservedObject private var sync = SyncCoordinator.shared
    @Environment(\.openWindow) private var openWindow
    @Environment(\.openSettings) private var openSettings
    @State private var states: [String: LocationState] = [:]
    @State private var paused = FileProviderDomains.paused
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @AppStorage(DockPolicy.key, store: AppGroup.defaults) private var menuBarOnly = false
    @AppStorage(LaunchPolicy.key, store: AppGroup.defaults) private var startMinimized = false
    @AppStorage(Appearance.key, store: AppGroup.defaults) private var appearance = Appearance.system.rawValue
    @AppStorage(AppIconColor.storageKey, store: AppGroup.defaults) private var iconColor = "default"
    @State private var refreshing = false
    @ScaledMetric(relativeTo: .headline) private var appIconSide: CGFloat = 30
    @ScaledMetric(relativeTo: .body) private var panelWidth: CGFloat = 320

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            if model.servers.isEmpty {
                emptyTile
            } else {
                ForEach(model.servers) { folderTile($0) }
                if overall != .active { attentionTile }
                if !sync.pairs.isEmpty { syncTile }
            }
            Divider().padding(.top, 2)
            footer
        }
        .padding(12)
        .frame(width: panelWidth)
        .fixedSize(horizontal: false, vertical: true)
        .tint(AppIconColor.tint(for: iconColor))
        .task { await refresh() }
        .onChange(of: menuBarOnly) { _, _ in DockPolicy.apply() }
        .onChange(of: appearance) { _, v in (Appearance(rawValue: v) ?? .system).applyToWindows() }
        .onChange(of: iconColor) { _, v in AppIconColor.apply(v) }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in Task { await refresh() } }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: appIconSide, height: appIconSide)
            VStack(alignment: .leading, spacing: 1) {
                Text("Unraid Drive").font(.headline)
                // The dot and one line; a click opens the Status page with every check.
                Button { showStatus() } label: {
                    HStack(spacing: 5) {
                        HealthDot(health: worstHealth)
                        Text(statusLine).foregroundStyle(.secondary)
                    }
                    .font(.subheadline)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .help(Text(worstHealth.map { $0.reasons.isEmpty ? String(localized: "All fine") : $0.reasons.joined(separator: " · ") } ?? String(localized: "Checking…")))
            }
            Spacer(minLength: 4)
            Button {
                Task { paused.toggle(); await FileProviderDomains.setPaused(paused, servers: model.servers); await refresh() }
            } label: { Label(paused ? "Resume sync" : "Pause sync", systemImage: paused ? "play.fill" : "pause.fill") }
            .buttonStyle(PanelIconButtonStyle())
            .help(paused ? Text("Resume sync") : Text("Pause sync"))
            .disabled(model.servers.isEmpty)
            gear
        }
    }

    private var statusLine: LocalizedStringKey {
        if model.servers.isEmpty { return "No server configured" }
        if overall != .active { return overall.label }
        switch worstHealth?.level {
        case .warning: return "Warnings"
        case .error: return "Problems"
        case .none, .unknown: return "Checking…"
        default: return "Up to date"
        }
    }

    private var gear: some View {
        Menu {
            Button("Settings…") { showSettings() }.keyboardShortcut(",")
            Button("Activity…") { open("activity") }
            Button("Offline files…") { open("storage") }
            Divider()
            Button("About Unraid Drive…") { open("about") }
            Link("Help", destination: URL(string: "https://github.com/sidimam/unraid-drive/wiki")!)
            Link("Send feedback", destination: URL(string: "https://github.com/sidimam/unraid-drive/issues")!)
            Divider()
            Toggle(isOn: Binding(get: { launchAtLogin }, set: { setLaunchAtLogin($0) })) { Text("Launch at login") }
            Toggle(isOn: $menuBarOnly) { Text("Show only in the menu bar") }
            Toggle(isOn: $startMinimized) { Text("Start without a window") }
            Picker("Theme", selection: $appearance) {
                ForEach(Appearance.allCases) { a in Label(a.label, systemImage: a.icon).tag(a.rawValue) }
            }
            Picker("App colour", selection: $iconColor) {
                ForEach(AppIconColor.all) { c in Text(c.label).tag(c.key) }
            }
            Divider()
            Button("Quit Unraid Drive") { NSApp.terminate(nil) }.keyboardShortcut("q")
        } label: { Label("Settings", systemImage: "gearshape.fill") }
        .menuStyle(.button)
        .buttonStyle(PanelIconButtonStyle())
        .menuIndicator(.hidden)
        .fixedSize()
    }

    // MARK: Tiles

    private func folderTile(_ server: ServerConfig) -> some View {
        Button { Task { await FileProviderDomains.revealInFinder(server) } } label: {
            HStack(spacing: 12) {
                Image(systemName: "folder.fill").font(.title).foregroundStyle(AppIconColor.currentTint)
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: server.name).font(.body.weight(.semibold)).foregroundStyle(.primary).lineLimit(1)
                    Text(model.servers.count > 1 ? state(of: server).label : "Open in Finder").font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.forward").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
            }
        }
        .buttonStyle(PanelTileStyle())
        .help(Text("Open in Finder"))
    }

    private var attentionTile: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label { Text(overall.label).font(.body.weight(.semibold)) } icon: { Image(systemName: overall.symbol).foregroundStyle(overall.color) }
            Text(statusDetail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            if overall == .disabled {
                Button("Enable in System Settings…") { FileProviderDomains.openSystemSettings() }
            }
            if overall == .needsCredentials, let s = model.servers.first(where: { state(of: $0) == .needsCredentials }) {
                Button("Enter credentials…") { signIn(s) }
            }
            if overall == .paused {
                Button("Resume sync") { Task { paused = false; await FileProviderDomains.setPaused(false, servers: model.servers); await refresh() } }
            }
        }
        .controlSize(.small)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PanelTileStyle.shape.fill(.quaternary.opacity(0.6)))
    }

    private var syncTile: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Sync").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            ForEach(sync.pairs) { p in SyncPairRow(pair: p, progress: sync.progress[p.id]).font(.callout) }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PanelTileStyle.shape.fill(.quaternary.opacity(0.6)))
    }

    private var emptyTile: some View {
        Button { showMainWindow(); DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { NotificationCenter.default.post(name: AppNavigation.addProfile, object: nil) } } label: {
            HStack(spacing: 12) {
                Image(systemName: "externaldrive.badge.plus").font(.title).foregroundStyle(AppIconColor.currentTint)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Add server…").font(.body.weight(.semibold)).foregroundStyle(.primary)
                    Text("Its shares then appear in the Finder sidebar.").font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
        .buttonStyle(PanelTileStyle())
    }

    // MARK: State

    private func state(of s: ServerConfig) -> LocationState {
        if !s.isDemo, model.client(for: s) == nil { return .needsCredentials }
        return states[s.id] ?? .missing
    }

    private var overall: LocationState {
        if model.servers.isEmpty { return .missing }
        if paused { return .paused }
        let all = model.servers.map { state(of: $0) }
        if all.contains(.needsCredentials) { return .needsCredentials }
        if all.contains(.disabled) { return .disabled }
        if all.contains(.disconnected) { return .disconnected }
        if all.contains(.missing) { return .missing }
        return .active
    }

    private var statusDetail: LocalizedStringKey {
        switch overall {
        case .active: return "The Finder shows your shares; files download when you open them."
        case .paused: return "Nothing is synced until you resume."
        case .disabled: return "Enable Unraid Drive under Login Items & Extensions › File Providers."
        case .disconnected: return "The gateway cannot be reached right now."
        case .missing: return "Open the preferences to register the location."
        case .needsCredentials: return "Enter the API key (and Unraid login) for this server on this Mac."
        }
    }

    private func signIn(_ s: ServerConfig) {
        if let url = URL(string: "unraiddrive://signin?server=\(s.id)") { NSWorkspace.shared.open(url) }
        NSApp.activate(ignoringOtherApps: true)
    }

    // MARK: Footer

    private var footer: some View {
        HStack {
            Button("Open Unraid Drive") { showMainWindow() }
            Spacer()
            Button {
                Task {
                    refreshing = true
                    await model.signalAllDomains()           // ask the system to re-enumerate every location
                    try? await Task.sleep(for: .milliseconds(600))
                    await refresh(); refreshing = false
                }
            } label: {
                if refreshing { ProgressView().controlSize(.small) } else { Label("Refresh", systemImage: "arrow.clockwise").labelStyle(.iconOnly) }
            }
            .disabled(model.servers.isEmpty || refreshing)
            .help(Text("Asks the Finder to re-read every location from the gateway and reloads status, activity and health."))
        }
        .buttonStyle(.borderless)
    }

    // MARK: Helpers

    private func refresh() async {
        states = await FileProviderDomains.states()
        paused = FileProviderDomains.paused
        feed.reload()
        for s in model.servers { await model.refreshHealth(s) }
    }

    /// The worst health among the configured servers (nil while nothing was checked yet).
    private var worstHealth: ServerHealth? {
        let all = model.servers.compactMap { model.health[$0.id] }
        guard !all.isEmpty else { return nil }
        return all.max { $0.level < $1.level }
    }

    /// The server whose status the dot shows: the one in the worst state.
    private var worstServer: ServerConfig? {
        model.servers.max { (model.health[$0.id]?.level ?? .unknown) < (model.health[$1.id]?.level ?? .unknown) } ?? model.servers.first
    }

    private func open(_ id: String) {
        openWindow(id: id)
        NSApp.activate(ignoringOtherApps: true)
        // An accessory app has no Dock icon to click: make sure the window comes to the front.
        DispatchQueue.main.async { NSApp.windows.first { $0.identifier?.rawValue.hasPrefix(id) == true || $0.isKeyWindow }?.makeKeyAndOrderFront(nil) }
    }
    private func showMainWindow() { open("main") }
    private func showSettings() {
        NSApp.activate(ignoringOtherApps: true)
        openSettings()
    }
    private func showStatus() {
        guard let s = worstServer else { showMainWindow(); return }
        showMainWindow()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { NotificationCenter.default.post(name: AppNavigation.showStatus, object: s.id) }
    }

    private func setLaunchAtLogin(_ on: Bool) {
        LoginItem.set(on)
        launchAtLogin = LoginItem.isEnabled
    }
}

/// A Control Center–style module: rounded, softly filled, highlighted on hover and press.
struct PanelTileStyle: ButtonStyle {
    static let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
    func makeBody(configuration: Configuration) -> some View {
        Tile(configuration: configuration)
    }
    private struct Tile: View {
        let configuration: ButtonStyleConfiguration
        @State private var hovering = false
        var body: some View {
            configuration.label
                .padding(.horizontal, 12).padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(PanelTileStyle.shape)
                .background(PanelTileStyle.shape.fill(Color.primary.opacity(configuration.isPressed ? 0.16 : (hovering ? 0.10 : 0.06))))
                .onHover { hovering = $0 }
                .animation(.easeOut(duration: 0.12), value: hovering)
        }
    }
}

/// Round icon buttons of the panel header (pause, gear), like the toggles of Control Center.
struct PanelIconButtonStyle: ButtonStyle {
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 28
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(.iconOnly)
            .imageScale(.medium)
            .foregroundStyle(.primary)
            .frame(width: side, height: side)
            .background(Circle().fill(Color.primary.opacity(configuration.isPressed ? 0.18 : 0.08)))
            .contentShape(Circle())
    }
}

// MARK: - Activity window

/// 1.5.9: every upload, download and change of the Finder locations, in a table (gear › Activity…);
/// "Errors" keeps only what failed (it used to be a separate Error list window).
struct ActivityView: View {
    @EnvironmentObject private var feed: ActivityFeed
    @State private var onlyErrors = false

    var body: some View {
        let events = onlyErrors ? feed.errors : feed.events
        Group {
            if events.isEmpty {
                ContentUnavailableView {
                    Label(onlyErrors ? "No errors" : "Nothing to show yet", systemImage: "checkmark.icloud")
                } description: {
                    Text(onlyErrors ? "Files that could not be uploaded or downloaded are listed here." : "Files you open or change in the Finder appear here.")
                }
            } else {
                Table(events) {
                    TableColumn("Name") { e in
                        Label { Text(verbatim: e.name) } icon: { Image(systemName: e.symbol).foregroundStyle(e.failed ? Color.red : AppIconColor.currentTint) }
                            .help(Text(verbatim: e.path))
                    }
                    TableColumn("Event") { e in Text(e.subtitle).foregroundStyle(e.failed ? Color.red : Color.secondary) }
                    TableColumn("Time") { e in Text(e.date, format: .dateTime.day().month().hour().minute()).foregroundStyle(.secondary) }
                        .width(min: 90, ideal: 120)
                    TableColumn("Size") { e in Text(e.bytes.map { ByteCountFormatter.string(fromByteCount: $0, countStyle: .file) } ?? "—").foregroundStyle(.secondary).monospacedDigit() }
                        .width(min: 60, ideal: 80)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Picker("Show", selection: $onlyErrors) {
                    Text("All").tag(false)
                    Text("Errors").tag(true)
                }
                .pickerStyle(.segmented)
                .fixedSize()
            }
            ToolbarItem(placement: .primaryAction) {
                Button { feed.clear() } label: { Label("Clear", systemImage: "trash") }
                    .disabled(feed.events.isEmpty)
                    .help(Text("Clear"))
            }
        }
        .frame(minWidth: 560, idealWidth: 640, minHeight: 360, idealHeight: 440)
    }
}

// MARK: - Offline files window

/// Space used on this Mac by files kept locally (materialised by the system), per server, with a button to evict them.
struct StorageView: View {
    @EnvironmentObject private var model: ServersModel
    @State private var usage: [String: (count: Int, bytes: Int64)] = [:]
    @State private var working = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Storage on this Mac").font(.title2.weight(.semibold)).foregroundStyle(AppIconColor.currentTint)
            Text("Files you open are kept on disk so they open instantly next time; the system removes them when space runs low. Free the space now if you prefer.").foregroundStyle(.secondary)
            Text("Folders and files with changes still uploading are kept.").font(.callout).foregroundStyle(.secondary)
            ForEach(model.servers) { s in
                let u = usage[s.id]
                HStack {
                    Image(systemName: "externaldrive.connected.to.line.below").font(.title2).foregroundStyle(AppIconColor.currentTint)
                    VStack(alignment: .leading) {
                        Text(s.name).font(.headline)
                        Text(u.map { "\($0.count) files · \(ByteCountFormatter.string(fromByteCount: $0.bytes, countStyle: .file))" } ?? "Calculating…").font(.callout).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button(working ? "Freeing…" : "Free up space") { Task { await evict(s) } }.disabled(working || (u?.count ?? 0) == 0)
                }
                .padding(12).background(RoundedRectangle(cornerRadius: 12).fill(Color(nsColor: .controlBackgroundColor)))
            }
            Spacer()
        }
        .padding(20).frame(minWidth: 520, minHeight: 320)
        .task { await measure() }
    }

    private func measure() async {
        for s in model.servers {
            let domain = FileProviderDomains.domain(for: s)
            let files = await MaterializedItems.list(for: domain).filter { $0.contentType != .folder && $0.itemIdentifier != .rootContainer }
            var bytes: Int64 = 0
            let mgr = NSFileProviderManager(for: domain)
            for item in files {
                // Size on disk of the local copy (documentSize is not reported for materialised items).
                if let url = try? await mgr?.getUserVisibleURL(for: item.itemIdentifier),
                   let v = try? url.resourceValues(forKeys: [.totalFileAllocatedSizeKey, .fileSizeKey]) {
                    bytes += Int64(v.totalFileAllocatedSize ?? v.fileSize ?? 0)
                } else if let n = item.documentSize??.int64Value { bytes += n }
            }
            usage[s.id] = (files.count, bytes)
        }
    }
    private func evict(_ s: ServerConfig) async {
        working = true; defer { working = false }
        _ = await MaterializedItems.evictAll(for: FileProviderDomains.domain(for: s))
        await measure()
    }
}

/// Collects the items the system currently keeps on disk for a domain.
enum MaterializedItems {
    static func list(for domain: NSFileProviderDomain) async -> [NSFileProviderItem] {
        guard let mgr = NSFileProviderManager(for: domain) else { return [] }
        let enumerator = mgr.enumeratorForMaterializedItems()
        return await withCheckedContinuation { cont in
            let observer = Observer { cont.resume(returning: $0) }
            enumerator.enumerateItems(for: observer, startingAt: NSFileProviderPage(NSFileProviderPage.initialPageSortedByName as Data))
        }
    }
    /// Evicts every materialised file of the domain (folders stay); returns how many were evicted.
    static func evictAll(for domain: NSFileProviderDomain) async -> Int {
        guard let mgr = NSFileProviderManager(for: domain) else { return 0 }
        var n = 0
        for item in await list(for: domain) where item.contentType != .folder && item.itemIdentifier != .rootContainer {
            do { try await mgr.evictItem(identifier: item.itemIdentifier); n += 1 } catch { NSLog("evict %@: %@", item.filename, error.localizedDescription) }
        }
        return n
    }

    private final class Observer: NSObject, NSFileProviderEnumerationObserver {
        var items: [NSFileProviderItem] = []
        let done: ([NSFileProviderItem]) -> Void
        init(done: @escaping ([NSFileProviderItem]) -> Void) { self.done = done }
        func didEnumerate(_ updatedItems: [NSFileProviderItemProtocol]) { items += updatedItems.compactMap { $0 as? NSFileProviderItem } }
        func finishEnumerating(upTo nextPage: NSFileProviderPage?) { done(items) }
        func finishEnumeratingWithError(_ error: Error) { done(items) }
    }
}

// MARK: - About window

struct AboutView: View {
    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "\(v) (\(b))"
    }
    var body: some View {
        VStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 96, height: 96)
            Text("Unraid Drive").font(.title.weight(.semibold))
            Text("Version \(version) · File Provider").foregroundStyle(.secondary)
            Text("© 2026 Simone Di Mambro. MIT License.").font(.callout).foregroundStyle(.secondary)
            Text("Apple TV playback of non-Apple formats: libmpv and FFmpeg (LGPL) via MPVKit.").font(.footnote).foregroundStyle(.secondary)
            Text("Your Unraid shares in the Finder, through the unraid-gateway container.").font(.callout).multilineTextAlignment(.center)
            HStack(spacing: 16) {
                Link("Privacy", destination: URL(string: "https://github.com/sidimam/unraid-drive/blob/main/PRIVACY.md")!)
                Link("License", destination: URL(string: "https://github.com/sidimam/unraid-drive/blob/main/LICENSE")!)
                Link("Source code", destination: URL(string: "https://github.com/sidimam/unraid-drive")!)
            }.font(.callout)
        }
        .padding(28).frame(width: 380)
    }
}

/// Warning shown on the server page while the Finder location is disabled by the user.
struct LocationStateBanner: View {
    let server: ServerConfig
    @State private var state: LocationState?

    var body: some View {
        Group {
            if state == .disabled {
                Section {
                    Label("The Finder location is disabled. Enable Unraid Drive under System Settings › General › Login Items & Extensions › File Providers.", systemImage: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                    Button { FileProviderDomains.openSystemSettings() } label: { Label("Enable in System Settings…", systemImage: "gearshape") }
                }
            }
        }
        .task { await check() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in Task { await check() } }
    }
    private func check() async { state = await FileProviderDomains.states()[server.id] ?? .missing }
}
#endif
