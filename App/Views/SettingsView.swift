import SwiftUI
#if os(macOS)
import ServiceManagement
#endif
import UnraidGatewayKit

/// The topics of Settings (1.5.8), like the system Settings app: a list of topics, each opening its
/// own page, and from there the deeper pages (a profile, the configuration password, the license…).
enum SettingsTopic: String, Hashable, Identifiable {
    case profiles, general, icloud, diagnostics, info
    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .profiles: return "Profiles"
        case .general: return "General"
        case .icloud: return "iCloud"
        case .diagnostics: return "Diagnostics and log"
        case .info: return "App info"
        }
    }
    var icon: String {
        switch self {
        case .profiles: return "externaldrive.fill"
        case .general: return "gearshape.fill"
        case .icloud: return "icloud.fill"
        case .diagnostics: return "waveform.path.ecg"
        case .info: return "info"
        }
    }
    var color: Color {
        switch self {
        case .profiles: return .orange
        case .general: return .gray
        case .icloud: return .blue
        case .diagnostics: return .green
        case .info: return .gray
        }
    }
}

/// App settings laid out like the system Settings app (1.5.8). iPhone (and every compact width):
/// a list of topics, each pushed as its own page, then deeper pages pushed from there. iPad, iPhone
/// Duo open, Vision Pro and Mac: two columns like the Settings app of iPadOS, topics on the left and
/// the chosen topic on the right, where its pages are pushed in the same way.
struct SettingsView: View {
    /// Present the "Add a profile" form as soon as the sheet appears (quick action, menu bar panel).
    var addProfileOnAppear = false
    @State private var adding = false
    @State private var pairTV = false
    /// The topic shown in the right column (two-column layout).
    @State private var selected: SettingsTopic? = .profiles
    @EnvironmentObject private var model: ServersModel
    @EnvironmentObject private var cloud: CloudSync
    @Environment(\.dismiss) private var dismiss
    #if os(macOS)
    @Environment(\.openWindow) private var openWindow
    #endif
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    private var twoColumns: Bool { sizeClass != .compact }
    #else
    private let twoColumns = true
    #endif

    /// Settings › Help and what's new. The walkthrough is a sheet of the main window: on the Mac (1.5.9)
    /// Settings is its own window, so close it and bring the main window forward first (it may be
    /// hidden in menu-bar mode or closed), otherwise the sheet opens where nobody sees it.
    private func showHelp() {
        #if os(macOS)
        // The Settings scene's window has an identifier containing "Settings" (see LaunchPolicy).
        let settings = NSApp.windows.filter { ($0.identifier?.rawValue ?? "").contains("Settings") }
        if settings.isEmpty { NSApp.keyWindow?.close() } else { settings.forEach { $0.close() } }
        if !LaunchPolicy.showMainWindow() { openWindow(id: "main") }
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            NSApp.windows.first { ($0.identifier?.rawValue ?? "").hasPrefix("main") }?.makeKeyAndOrderFront(nil)
            NotificationCenter.default.post(name: AppNavigation.showWalkthrough, object: nil)
        }
        #else
        NotificationCenter.default.post(name: AppNavigation.showWalkthrough, object: nil)
        #endif
    }

    var body: some View {
        Group {
            if twoColumns { columns } else { stack }
        }
        .sheet(isPresented: $pairTV) { PairTVView() }
        .sheet(isPresented: $adding) { AddServerView().presentationDetents([.large]) }
        .onAppear { if addProfileOnAppear { selected = .profiles; adding = true } }
        .onReceive(NotificationCenter.default.publisher(for: AppNavigation.addProfile)) { _ in selected = .profiles; adding = true }
        #if os(macOS)
        .onReceive(NotificationCenter.default.publisher(for: AppNavigation.addProfileInSettings)) { _ in selected = .profiles; adding = true }
        .frame(minWidth: 780, idealWidth: 860, minHeight: 520, idealHeight: 620)
        #endif
    }

    /// iPhone: the topics, then drill-down.
    private var stack: some View {
        NavigationStack {
            topics(selection: nil)
                .navigationDestination(for: SettingsTopic.self) { page($0) }
                .navigationTitle("Settings")
                .toolbar { doneButton }
        }
    }

    /// iPad, Vision Pro, Mac: topics on the left, the chosen one on the right.
    @ViewBuilder private var columns: some View {
        #if os(macOS)
        // A NavigationSplitView inside a sheet keeps its sidebar too narrow on the Mac: two fixed
        // columns instead, the topics selected by tag.
        HStack(spacing: 0) {
            topics(selection: $selected)
                .listStyle(.sidebar)
                .frame(width: 250)
            Divider()
            NavigationStack { page(selected ?? .profiles) }
                .id(selected)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        // 1.5.9: the app's Settings window (⌘,) closes with its own button: no Done.
        #else
        NavigationSplitView(columnVisibility: .constant(.all)) {
            topics(selection: $selected)
                .navigationTitle("Settings")
                // Both columns always shown, like the Settings app of iPadOS: no sidebar button.
                .toolbar(removing: .sidebarToggle)
                .toolbar { doneButton }
        } detail: {
            NavigationStack { page(selected ?? .profiles) }
                .id(selected)
        }
        .navigationSplitViewStyle(.balanced)
        #endif
    }

    private var doneButton: some ToolbarContent {
        ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
    }

    // MARK: Topics

    @ViewBuilder private func topics(selection: Binding<SettingsTopic?>?) -> some View {
        let list = Group {
            Section {
                topicRow(.profiles, value: model.current?.name)
            }
            Section {
                topicRow(.general)
                Button { AppNotifications.openSystemSettings() } label: {
                    SettingsRow(title: "Notifications", icon: "bell.badge.fill", color: .red, external: true)
                }
                .buttonStyle(.plain)
                if model.servers.contains(where: { !$0.isDemo }) {
                    Button { pairTV = true } label: { SettingsRow(title: "Pair an Apple TV", icon: "appletv.fill", color: .gray) }
                        .buttonStyle(.plain)
                }
                topicRow(.icloud, value: cloud.enabled ? String(localized: "On") : String(localized: "Off"))
            }
            Section {
                topicRow(.diagnostics)
                Button { showHelp() } label: {
                    SettingsRow(title: "Help and what's new", icon: "questionmark", color: .purple)
                }
                .buttonStyle(.plain)
            }
            Section {
                topicRow(.info)
            }
        }
        if let selection {
            List(selection: selection) { list }
        } else {
            List { list }
        }
    }

    @ViewBuilder private func topicRow(_ t: SettingsTopic, value: String? = nil) -> some View {
        #if os(macOS)
        SettingsRow(title: t.title, icon: t.icon, color: t.color, value: value).tag(t)
        #else
        NavigationLink(value: t) { SettingsRow(title: t.title, icon: t.icon, color: t.color, value: value) }
        #endif
    }

    // MARK: Pages

    @ViewBuilder private func page(_ t: SettingsTopic) -> some View {
        switch t {
        case .profiles: ProfilesSettingsPage(adding: $adding)
        case .general: GeneralSettingsPage()
        case .icloud: ICloudSettingsPage()
        case .diagnostics: DiagnosticsView()
        case .info: AppInfoSettingsPage()
        }
    }
}

/// A topic row like the system Settings app: the icon on a coloured rounded square, the title and,
/// when there is one, the current value on the right.
struct SettingsRow: View {
    let title: LocalizedStringKey
    let icon: String
    let color: Color
    var value: String? = nil
    /// The row opens another app (the system Settings): an arrow instead of the chevron.
    var external = false
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 29

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .imageScale(.small)
                .foregroundStyle(.white)
                .frame(width: side, height: side)
                .background(color.gradient, in: RoundedRectangle(cornerRadius: side * 0.24, style: .continuous))
                .accessibilityHidden(true)
            Text(title)
            Spacer(minLength: 8)
            if let value { Text(value).foregroundStyle(.secondary).lineLimit(1) }
            if external { Image(systemName: "arrow.up.forward").imageScale(.small).foregroundStyle(.tertiary) }
        }
        .contentShape(Rectangle())
    }
}

/// The (i) of a Settings page: the page's explanation in a popover.
struct InfoButton: View {
    let text: Text
    @State private var shown = false
    var body: some View {
        Button { shown = true } label: { Label("Info", systemImage: "info.circle") }
            .popover(isPresented: $shown) {
                text.padding().frame(idealWidth: 380).fixedSize(horizontal: false, vertical: true)
                    .presentationCompactAdaptation(.popover)
            }
    }
}

extension View {
    /// The page's (i): in the navigation bar on iPhone, iPad and Vision Pro; on the Mac, where a sheet
    /// shows only the page title, in a strip above the page.
    @ViewBuilder func settingsInfo(_ text: Text) -> some View {
        #if os(macOS)
        self.safeAreaInset(edge: .top, spacing: 0) {
            HStack { Spacer(); InfoButton(text: text).labelStyle(.iconOnly).buttonStyle(.borderless).imageScale(.large) }
                .padding(.horizontal, 20).padding(.top, 8)
        }
        #else
        self.toolbar { ToolbarItem(placement: .primaryAction) { InfoButton(text: text) } }
        #endif
    }
}

// MARK: - Profiles

/// Settings › Profiles: the servers, their connections and credentials (build 42: they live here only).
struct ProfilesSettingsPage: View {
    @Binding var adding: Bool
    @EnvironmentObject private var model: ServersModel
    @EnvironmentObject private var cloud: CloudSync
    @State private var busy = false

    var body: some View {
        Form {
            Section {
                ForEach(model.servers) { s in
                    NavigationLink { ServerDetailView(server: s) } label: { ProfileRow(server: s, isCurrent: model.current?.id == s.id, health: model.health[s.id]) }
                        .contextMenu {
                            Button(role: .destructive) { Task { await model.remove(s) } } label: { Label("Remove", systemImage: "trash") }
                        }
                }
                .onDelete { idx in
                    let victims = idx.map { model.servers[$0] }
                    Task { for v in victims { await model.remove(v) } }
                }
            }
            Section {
                if cloud.shouldOfferRestore(localServers: model.servers) {
                    Button { Task { busy = true; await model.restoreFromCloudAndRegister(); busy = false } } label: { Label("Restore \(cloud.remoteServerCount) server(s) from iCloud", systemImage: "icloud.and.arrow.down") }.disabled(busy)
                }
                Button { adding = true } label: { Label("Add a profile", systemImage: "plus.circle") }
                if !model.hasDemo { Button { Task { await model.addDemo() } } label: { Label("Try the demo", systemImage: "sparkles") } }
            }
        }
        .groupedFormStyle()
        .navigationTitle("Profiles")
        .inlineNavigationTitle()
        .settingsInfo(Self.info)
    }

    private static var info: Text {
        #if os(macOS)
        Text("A profile is an Unraid server reached through its unraid-gateway, with its own connection mode and credentials. The app opens on the current profile; every profile is also a location in the Finder sidebar. Open a profile for its dashboard, shares to show, connection test and credentials; right-click to remove it.")
        #else
        Text("A profile is an Unraid server reached through its unraid-gateway, with its own connection mode and credentials. The app opens on the current profile; every profile is also a location in the Files app. Open a profile for its dashboard, shares to show, connection test and credentials; swipe left to remove it.")
        #endif
    }
}

// MARK: - General

/// Settings › General: theme, language, app colour and, on the Mac, how the app starts.
struct GeneralSettingsPage: View {
    #if os(macOS)
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @AppStorage(DockPolicy.key, store: AppGroup.defaults) private var menuBarOnly = false
    @AppStorage(LaunchPolicy.key, store: AppGroup.defaults) private var startMinimized = false
    #endif
    @AppStorage(Appearance.key, store: AppGroup.defaults) private var appearance = Appearance.system.rawValue
    @AppStorage(AppLanguage.key, store: AppGroup.defaults) private var language = AppLanguage.system.rawValue
    @AppStorage(AppIconColor.storageKey, store: AppGroup.defaults) private var iconColor = "default"

    var body: some View {
        Form {
            Section {
                Picker(selection: $appearance) {
                    ForEach(Appearance.allCases) { a in Label(a.label, systemImage: a.icon).tag(a.rawValue) }
                } label: { Label("Theme", systemImage: "circle.lefthalf.filled") }
                Picker(selection: $language) {
                    ForEach(AppLanguage.allCases) { l in Text(l.label).tag(l.rawValue) }
                } label: { Label("Language", systemImage: "globe") }
                .onChange(of: language) { _, v in (AppLanguage(rawValue: v) ?? .system).applySystemOverride() }
                #if os(iOS) || os(macOS)
                VStack(alignment: .leading, spacing: 8) {
                    Label("App colour", systemImage: "paintpalette")
                    IconColorPicker(selection: $iconColor)
                }
                .onChange(of: iconColor) { _, v in AppIconColor.apply(v) }
                #endif
            }
            #if os(macOS)
            Section {
                Toggle(isOn: Binding(get: { launchAtLogin }, set: { v in
                    LoginItem.set(v)
                    launchAtLogin = LoginItem.isEnabled })) { Label("Launch at login", systemImage: "power") }
                    .onAppear { launchAtLogin = LoginItem.isEnabled }
                Toggle(isOn: $menuBarOnly) { Label("Show only in the menu bar", systemImage: "menubar.rectangle") }
                    .onChange(of: menuBarOnly) { _, _ in DockPolicy.apply() }
                Toggle(isOn: $startMinimized) { Label("Start without a window", systemImage: "macwindow.badge.plus") }
            }
            #endif
        }
        .groupedFormStyle()
        .navigationTitle("General")
        .inlineNavigationTitle()
        .settingsInfo(Self.info)
    }

    private static var info: Text {
        #if os(macOS)
        Text("System follows the Mac settings for theme and language. A forced language applies to this app only; a few system-provided texts follow at the next launch. The icon colour also colours the app's titles, headers and controls, and the Dock icon while the app runs. “Start without a window” opens the app in the menu bar only (or menu bar and Dock, when the Dock icon is kept): the window comes back from the menu bar panel or the Dock icon. Launching at login always starts this way.")
        #else
        Text("System follows the device settings for theme and language. A forced language applies to this app only; a few system-provided texts follow at the next launch. The icon colour also colours the app's titles, headers and controls; Apple Vision Pro keeps the layered icon.")
        #endif
    }
}

// MARK: - iCloud

/// Settings › iCloud: the encrypted configuration synced through iCloud, its password, restore.
struct ICloudSettingsPage: View {
    @EnvironmentObject private var model: ServersModel
    @EnvironmentObject private var cloud: CloudSync
    @State private var busy = false
    @State private var confirmRemoveCloud = false
    @State private var continuityTick = 0

    private var info: Text {
        #if DEVELOPER_ID
        Text("When on, each profile — name, URL, connection mode, shares to show and its credentials — is saved in your iCloud, encrypted, so a new or reinstalled device gets it complete. After restoring or replacing a device, Restore brings the profiles back and registers this device on each gateway. Turning sync off keeps the copies in iCloud for the other devices. The demo server is never synced.")
            + Text(verbatim: "\n\n")
            + Text("Apple grants an iCloud Drive folder only to App Store apps: this Homebrew build reads and writes the encrypted configuration that iCloud Drive syncs from your other devices, and always keeps an encrypted copy in iCloud key-value storage.")
        #else
        Text("When on, each profile — name, URL, connection mode, shares to show and its credentials — is saved in your iCloud, encrypted, so a new or reinstalled device gets it complete. After restoring or replacing a device, Restore brings the profiles back and registers this device on each gateway. Turning sync off keeps the copies in iCloud for the other devices. The demo server is never synced.")
        #endif
    }

    var body: some View {
        Form {
            Section {
                Toggle(isOn: Binding(get: { cloud.enabled }, set: { v in Task { busy = true; await cloud.setEnabled(v); busy = false } })) {
                    Label("Sync configuration with iCloud", systemImage: "icloud")
                }.disabled(busy)
                // Always visible (build 37): until build 36 these rows only appeared while the switch
                // was on, which read as "the sync buttons disappeared".
                LabeledContent { Text("\(cloud.remoteServerCount)") } label: { Label("Servers in iCloud", systemImage: "externaldrive.badge.icloud") }
                #if DEVELOPER_ID
                if cloud.documentMode == .syncedFolder {
                    LabeledContent { Text("synced folder") } label: { Label("Homebrew build", systemImage: "shippingbox") }
                }
                #endif
                if let d = cloud.lastSync { LabeledContent { Text(d.formatted(date: .abbreviated, time: .shortened)) } label: { Label("Last sync", systemImage: "clock.arrow.2.circlepath") } }
                ConfigPasswordRow(cloud: cloud)
            }
            Section {
                Button { Task { busy = true; _ = await cloud.pull(); cloud.push(); busy = false } } label: { Label("Sync now", systemImage: "arrow.triangle.2.circlepath.icloud") }
                    .disabled(busy || !cloud.enabled)
                Button {
                    Task { busy = true; await model.restoreFromCloudAndRegister(); busy = false }
                } label: { Label("Restore \(cloud.remoteServerCount) server(s) from iCloud", systemImage: "arrow.down.circle") }
                    .disabled(busy || cloud.remoteServerCount == 0)
                if cloud.remoteServerCount > 0 {
                    Button(role: .destructive) { confirmRemoveCloud = true } label: { Label("Remove the configuration from iCloud", systemImage: "icloud.slash") }
                        .confirmationDialog("Remove the server list from iCloud?", isPresented: $confirmRemoveCloud) {
                            Button("Remove from iCloud", role: .destructive) { cloud.removeCloudCopy() }
                        } message: { Text("The other devices keep their configuration; only the shared copy in iCloud (profiles and their credentials) is deleted.") }
                }
                if let e = cloud.lastError { Label(e, systemImage: "exclamationmark.triangle").foregroundStyle(.red) }
            }
            Section {
                Toggle(isOn: Binding(get: { AppGroup.defaults.bool(forKey: Continuity.resumeKey) }, set: { AppGroup.defaults.set($0, forKey: Continuity.resumeKey); continuityTick += 1 })) {
                    Label("Open where I left off on another device", systemImage: "arrow.triangle.turn.up.right.diamond")
                }.id(continuityTick)
            }
        }
        .groupedFormStyle()
        .navigationTitle("iCloud")
        .inlineNavigationTitle()
        .settingsInfo(info)
    }
}

// MARK: - App info

/// Settings › App info: version, author, license and links.
struct AppInfoSettingsPage: View {
    private var versionString: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "\(v) (build \(b))"
    }

    var body: some View {
        Form {
            Section {
                LabeledContent { Text(versionString) } label: { Label("Unraid Drive", systemImage: "app.badge") }
                LabeledContent { Text("Simone Di Mambro") } label: { Label("Author", systemImage: "person") }
                NavigationLink { LicenseView() } label: { Label("License (MIT)", systemImage: "doc.text") }
            }
            Section {
                Link(destination: URL(string: "https://github.com/sidimam/unraid-drive")!) { Label("Source code", systemImage: "chevron.left.forwardslash.chevron.right") }
                Link(destination: URL(string: "https://github.com/sidimam/unraid-gateway")!) { Label("unraid-gateway (server side)", systemImage: "shippingbox") }
                Link(destination: URL(string: "https://github.com/sidimam/unraid-drive/wiki")!) { Label("Setup guide (wiki)", systemImage: "book") }
                Link(destination: URL(string: "https://github.com/sidimam/unraid-drive/issues")!) { Label("Report a problem", systemImage: "ladybug") }
                Link(destination: URL(string: "https://sidimam.github.io/unraid-drive/")!) { Label("Privacy policy", systemImage: "hand.raised") }
            }
        }
        .groupedFormStyle()
        .navigationTitle("App info")
        .inlineNavigationTitle()
        .settingsInfo(Text("Unraid Drive is an independent open-source project and is not affiliated with Lime Technology / Unraid. Unraid is a trademark of Lime Technology, Inc. The app talks only to your own gateway: no accounts, no analytics, no third-party servers."))
    }
}

/// A profile in Settings: icon by connection mode, name, user · host, the health dot and a mark on the current one.
struct ProfileRow: View {
    let server: ServerConfig
    let isCurrent: Bool
    let health: ServerHealth?
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: server.isDemo ? "sparkles" : (server.accessMode == .cloudflareAccess ? "cloud.fill" : "externaldrive.fill")).foregroundStyle(.tint).frame(minWidth: 24)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(server.name).font(.headline)
                    if isCurrent { Text("current").font(.caption2).padding(.horizontal, 6).padding(.vertical, 2).background(.tint.opacity(0.15), in: Capsule()).foregroundStyle(.tint) }
                }
                Text(server.isDemo ? String(localized: "Sample data, offline") : (server.username.map { "\($0) · " } ?? "") + (server.url.host ?? server.url.absoluteString)).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            HealthDot(health: health)
        }
    }
}
