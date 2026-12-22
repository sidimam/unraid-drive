import SwiftUI
import UnraidGatewayKit

struct ServerDetailView: View {
    @EnvironmentObject private var model: ServersModel
    let server: ServerConfig
    @State private var dashboard: Dashboard?
    @State private var error: String?
    @State private var loading = false
    @State private var filesURL: URL?
    @State private var testing = false
    @State private var editing = false
    @State private var checking = false
    @State private var openSyncDebug = false
    @State private var confirmRebuild = false

    #if os(macOS)
    @State private var sharesExpanded = false
    @ScaledMetric(relativeTo: .body) private var gaugeWidth: CGFloat = 140
    #endif

    var body: some View {
        container {
            Section {
                // 1.5.9: the dot and one line; the checks and their remedies are on the Status page.
                HealthSummaryRow(server: server)
                if model.current?.id != server.id {
                    Button { model.select(server); NotificationCenter.default.post(name: AppNavigation.showFolders, object: nil) } label: { Label("Open its folders", systemImage: "folder.badge.gearshape") }
                }
                #if !os(macOS)
                if let filesURL {
                    Link(destination: filesURL) { Label("Open the Files app", systemImage: "folder") }
                }
                #endif
                NavigationLink { SharesPickerView(server: server) } label: {
                    LabeledContent { Text(model.current(server).selectedShares == nil ? String(localized: "All shares") : String(localized: "\(model.current(server).selectedShares?.count ?? 0) shares")) } label: {
                        Label("Shares to show", systemImage: "externaldrive.badge.checkmark")
                    }
                }
                if !server.isDemo {
                    NavigationLink { SyncSettingsView(server: server) } label: {
                        LabeledContent { Text(syncSummary) } label: { Label("Sync", systemImage: "arrow.triangle.2.circlepath") }
                    }
                }
                #if !os(macOS)
                Button { testing = true } label: { Label("Test connection", systemImage: "stethoscope") }
                if !server.isDemo {
                    Button { editing = true } label: { Label("Edit server or credentials", systemImage: "pencil") }
                    // 1.5.2: the Files/Finder location rebuilt on demand (fresh database and item cache) —
                    // the remedy when Files shows "Content unavailable" for this server.
                    Button { confirmRebuild = true } label: {
                        Label(checking ? String(localized: "Rebuilding…") : String(localized: "Rebuild the Files location"), systemImage: "arrow.clockwise.icloud")
                    }
                    .disabled(checking)
                }
                #endif
            }
            #if os(macOS)
            LocationStateBanner(server: server)
            #endif
            if server.isDemo {
                Section { Label("Demo server: sample data stored on this device only.", systemImage: "info.circle") }
            }

            if let error {
                Section {
                    Label(error, systemImage: "exclamationmark.triangle").foregroundStyle(.red)
                    Button("Run connection test") { testing = true }
                }
            }
            if let d = dashboard {
                systemSection(d)
                arraySection(d)
                sharesSection(d)
                dockerSection(d)
            } else if loading {
                Section { HStack { ProgressView(); Text("Loading dashboard…") } }
            }
        }
        .navigationTitle(Text(verbatim: server.name))
        #if os(macOS)
        .toolbar { macToolbar }
        #endif
        // `-openSync` (Debug): straight into the Sync screen (regression screenshots).
        .navigationDestination(isPresented: $openSyncDebug) { SyncSettingsView(server: server) }
        .confirmationDialog("Rebuild the Files location?", isPresented: $confirmRebuild, titleVisibility: .visible) {
            Button("Rebuild") { Task { checking = true; await model.maintainLocationsIfNeeded(force: true, only: server); await model.refreshHealth(server); checking = false } }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The location is removed and registered again: files already downloaded on this device are downloaded again when you open them, changes not yet uploaded are lost. Use it when Files shows \"Content unavailable\" for this server.")
        }
        .sheet(isPresented: $testing) { ConnectionTestView(server: server) }
        .sheet(isPresented: $editing, onDismiss: { Task { await load() } }) { AddServerView(editing: model.servers.first { $0.id == server.id } ?? server) }
        .refreshable { await load() }
        .task { await load(); filesURL = await FileProviderDomains.filesAppURL(server); await model.refreshHealth(server) }
        .onAppear {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-openSync") { DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { openSyncDebug = true } }
            #endif
        }
    }

    /// iPhone, iPad, Vision Pro: the inset list as before. Mac (1.5.9): a grouped form like System
    /// Settings, never wider than a comfortable reading width.
    @ViewBuilder private func container<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        #if os(macOS)
        Form { content() }
            .formStyle(.grouped)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        #else
        List { content() }
        #endif
    }

    #if os(macOS)
    /// Mac: the actions live in the toolbar (Open in Finder, and the rest in a menu), not in rows.
    @ToolbarContentBuilder private var macToolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            if filesURL != nil {
                Button { Task { await FileProviderDomains.revealInFinder(server) } } label: { Label("Open in Finder", systemImage: "folder") }
                    .help(Text("Open in Finder"))
            }
            Menu {
                Button { testing = true } label: { Label("Test connection", systemImage: "stethoscope") }
                if !server.isDemo {
                    Button { editing = true } label: { Label("Edit server or credentials", systemImage: "pencil") }
                    Divider()
                    Button { confirmRebuild = true } label: { Label("Rebuild the Files location", systemImage: "arrow.clockwise.icloud") }
                        .disabled(checking)
                }
            } label: { Label("More", systemImage: "ellipsis.circle") }
            .help(Text("More"))
        }
    }
    #endif

    private var syncSummary: String {
        let pairs = SyncStore.pairs(for: server.id)
        if pairs.isEmpty { return String(localized: "Off") }
        let active = pairs.filter(\.isActive).count
        return String(localized: "\(active) of \(pairs.count) active")
    }

    private func cpuLine(_ cpu: Dashboard.Info.CPU) -> String {
        let brand = cpu.brand ?? ""
        let cores = cpu.cores ?? 0
        let threads = cpu.threads ?? 0
        return "\(brand) · \(cores)C/\(threads)T"
    }

    @ViewBuilder private func systemSection(_ d: Dashboard) -> some View {
        Section(header: SectionTitle("System")) {
            LabeledContent("Hostname", value: d.info?.os?.hostname ?? "—")
            LabeledContent("Unraid", value: d.info?.os?.release ?? "—")
            if let cpu = d.info?.cpu { LabeledContent("CPU", value: cpuLine(cpu)) }
            if let p = d.metrics?.cpu?.percentTotal { gauge("CPU load", p) }
            if let p = d.metrics?.memory?.percentTotal { gauge("Memory", p) }
            NavigationLink { SystemInfoView(server: server) } label: { Label("System information", systemImage: "info.circle") }
        }
    }

    @ViewBuilder private func arraySection(_ d: Dashboard) -> some View {
        Section(header: SectionTitle("Array")) {
            LabeledContent("State") {
                Text(d.array?.state ?? "—").foregroundStyle(d.array?.state == "STARTED" ? .green : .orange)
            }
            if let c = d.arrayBytes {
                let pct = Double(c.used) / Double(max(c.total, 1)) * 100
                gauge("Used \(bytes(c.used)) of \(bytes(c.total))", pct)
            }
            if let p = d.array?.parityCheckStatus, p.running == true {
                LabeledContent("Parity check", value: String(p.progress ?? 0) + "%")
            }
            ForEach(d.array?.disks ?? [], id: \.name) { disk in
                diskRow(disk)
            }
        }
    }

    @ViewBuilder private func sharesSection(_ d: Dashboard) -> some View {
        let shares = (d.shares ?? []).filter { $0.used != nil }
        #if os(macOS)
        // Mac: the long list stays folded until asked for.
        Section(isExpanded: $sharesExpanded) {
            ForEach(shares, id: \.name) { s in shareRow(s) }
        } header: {
            Text("Shares (\(shares.count))")
        }
        #else
        Section(header: SectionTitle("Shares")) {
            ForEach(shares, id: \.name) { s in
                shareRow(s)
            }
        }
        #endif
    }

    /// Only the container that serves this app is relevant here; the rest of the Docker
    /// list belongs to Unraid's own UI.
    static func isGateway(_ c: Dashboard.Container) -> Bool {
        let haystack = ([c.image ?? ""] + c.names).joined(separator: " ").lowercased()
        return haystack.contains("unraid-gateway")
    }

    @ViewBuilder private func dockerSection(_ d: Dashboard) -> some View {
        let gateway = (d.docker?.containers ?? []).filter { Self.isGateway($0) }
        Section {
            if gateway.isEmpty {
                Label("No unraid-gateway container found in Docker.", systemImage: "questionmark.circle").foregroundStyle(.secondary)
            } else {
                ForEach(gateway) { c in containerRow(c) }
            }
        } header: {
            Text("Gateway container")
        } footer: {
            #if !os(macOS)
            Text("The container this app talks to. Other containers are managed from the Unraid web UI.")
            #endif
        }
    }

    private func diskRow(_ disk: Dashboard.Array.Disk) -> some View {
        let temp: String = disk.temp.map { String($0) + "°C" } ?? ""
        let status: String = disk.status ?? ""
        let ok: Bool = status == "DISK_OK"
        return LabeledContent(disk.name) {
            HStack {
                Text(temp)
                Text(status).foregroundStyle(ok ? Color.secondary : Color.orange)
            }.font(.callout)
        }
    }

    private func containerRow(_ c: Dashboard.Container) -> some View {
        let color: Color = c.state == "RUNNING" ? .green : (c.state == "PAUSED" ? .orange : .gray)
        let webURL: URL? = c.webUiUrl.flatMap { URL(string: $0) }
        return HStack {
            Circle().fill(color).frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 1) {
                Text(c.displayName)
                Text(c.image ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            if c.isUpdateAvailable == true { Image(systemName: "arrow.down.circle").foregroundStyle(.blue) }
            if let webURL { Link(destination: webURL) { Image(systemName: "safari") } }
        }
        #if os(macOS)
        .help(Text("The container this app talks to. Other containers are managed from the Unraid web UI."))
        #endif
    }

    private func shareRow(_ s: Dashboard.Share) -> some View {
        let used = bytes((s.used ?? 0) * 1024)
        #if os(macOS)
        // Mac: one line per share; the description is the tooltip.
        return LabeledContent { Text("\(used) used").foregroundStyle(.secondary) } label: { Text(s.name) }
            .help(Text(verbatim: s.comment ?? ""))
        #else
        return VStack(alignment: .leading, spacing: 2) {
            HStack { Text(s.name); Spacer(); Text("\(used) used").foregroundStyle(.secondary).font(.callout) }
            if let c = s.comment, !c.isEmpty { Text(c).font(.caption).foregroundStyle(.secondary) }
        }
        #endif
    }

    private func gauge(_ title: LocalizedStringKey, _ percent: Double) -> some View {
        #if os(macOS)
        // Mac: label on the left, a short bar and the value on the right, like System Settings › Storage.
        LabeledContent {
            HStack(spacing: 8) {
                ProgressView(value: min(max(percent, 0), 100), total: 100)
                    .frame(width: gaugeWidth)
                    .tint(percent > 90 ? .red : (percent > 75 ? .orange : AppIconColor.currentTint))
                Text("\(Int(percent.rounded()))%").foregroundStyle(.secondary).monospacedDigit()
            }
        } label: { Text(title) }
        #else
        VStack(alignment: .leading, spacing: 4) {
            HStack { Text(title); Spacer(); Text("\(Int(percent.rounded()))%").foregroundStyle(.secondary) }.font(.callout)
            ProgressView(value: min(max(percent, 0), 100), total: 100).tint(percent > 90 ? .red : (percent > 75 ? .orange : AppIconColor.currentTint))
        }
        #endif
    }

    private func bytes(_ n: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: n, countStyle: .binary)
    }

    private func load() async {
        guard let client = model.client(for: server) else { error = String(localized: "This profile has no credentials: open it and use Edit to enter them."); return }
        loading = true; defer { loading = false }
        do {
            dashboard = try await client.graphQL(Dashboard.query, as: Dashboard.self)
            error = nil
            if let root = try? await client.list("/") { await model.adoptServerIDsIfNeeded(server, entries: root.entries) }
        } catch {
            self.error = error.localizedDescription
        }
    }
}
