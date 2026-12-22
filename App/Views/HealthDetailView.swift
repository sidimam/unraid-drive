import SwiftUI
import UnraidGatewayKit

/// 1.5.9: the full status page behind the health dot. The dot and its one-line title stay short
/// (server page, explorer, Mac menu bar panel); here every check is listed — gateway, credentials,
/// Files/Finder location, transfers, device registration, shares, sync — with a green tick when it
/// is fine, or the problem and the action that fixes it.
struct HealthDetailView: View {
    @EnvironmentObject private var model: ServersModel
    let server: ServerConfig
    @State private var checking = false
    @State private var editing = false
    @State private var testing = false

    private static let sources: [ServerHealth.Source] = [.gateway, .credentials, .location, .transfers, .device, .shares, .sync]

    private var health: ServerHealth? { model.health[server.id] }

    var body: some View {
        Form {
            Section {
                HStack(spacing: 12) {
                    HealthDot(health: health)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(HealthDot.title(health)).font(.headline)
                        Text(summary).font(.callout).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 2)
            }
            Section("Checks") {
                ForEach(Self.sources, id: \.self) { source in checkRow(source) }
            }
            Section {
                Button { Task { await recheck() } } label: {
                    Label(checking ? String(localized: "Checking…") : String(localized: "Check again"), systemImage: "arrow.clockwise")
                }
                .disabled(checking)
                Button { testing = true } label: { Label("Test connection", systemImage: "stethoscope") }
                if let date = health?.date, health?.level != .unknown {
                    LabeledContent("Last check") { Text(date, style: .time) }
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Status")
        .sheet(isPresented: $testing) { ConnectionTestView(server: server) }
        .sheet(isPresented: $editing) { AddServerView(editing: model.servers.first { $0.id == server.id } ?? server) }
        .task { await model.refreshHealth(server) }
    }

    private var summary: LocalizedStringKey {
        switch health?.level {
        case .ok: return "Gateway, credentials, Files/Finder location and transfers look fine."
        case .warning, .error: return "Problems found: \(health?.issues.count ?? 0)"
        default: return "Checking the gateway…"
        }
    }

    @ViewBuilder private func checkRow(_ source: ServerHealth.Source) -> some View {
        let issues = health?.issues.filter { $0.source == source } ?? []
        if issues.isEmpty {
            LabeledContent {
                if health == nil || health?.level == .unknown { ProgressView().controlSize(.small) }
                else { Text("No problems").foregroundStyle(.secondary) }
            } label: {
                Label { Text(Self.title(source)) } icon: {
                    Image(systemName: health == nil ? "circle.dotted" : "checkmark.circle.fill").foregroundStyle(health == nil ? Color.secondary : Color.green)
                }
            }
        } else {
            ForEach(issues) { issue in issueRow(issue) }
        }
    }

    private func issueRow(_ issue: ServerHealth.Issue) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: issue.level == .error ? "exclamationmark.octagon.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(issue.level == .error ? .red : .orange)
            VStack(alignment: .leading, spacing: 4) {
                Text(Self.title(issue.source))
                Text(issue.detail).font(.callout).foregroundStyle(.secondary)
                action(issue.action).font(.callout)
            }
        }
        .padding(.vertical, 2)
    }

    @ViewBuilder private func action(_ action: ServerHealth.Action) -> some View {
        switch action {
        case .openSystemSettings:
            #if os(macOS)
            Button("Open System Settings") { LocationErrorText.openExtensionsSettings() }
            #else
            Button(checking ? "Checking…" : "Check now") { Task { await recheck(maintain: true) } }.disabled(checking)
            #endif
        case .checkLocation:
            Button(checking ? "Checking…" : "Check now") { Task { await recheck(maintain: true) } }.disabled(checking)
        case .signIn:
            Button("Edit server or credentials") { editing = true }
        case .openDiagnostics:
            NavigationLink { DiagnosticsView() } label: { Text("Open Diagnostics and log") }
        case .openSync:
            NavigationLink { SyncSettingsView(server: server) } label: { Text("Open Sync") }
        case .reRegister:
            Button("Connect again") { Task { await model.registerRestoredDevices(timeout: 20); await model.refreshHealth(server) } }
        case .retryTransfers:
            Button("Refresh the Files location") { Task { await FileProviderDomains.signal(server); await model.refreshHealth(server) } }
        case .none:
            EmptyView()
        }
    }

    private func recheck(maintain: Bool = false) async {
        checking = true
        if maintain { await model.maintainLocationsIfNeeded(force: true, only: server) }
        await model.refreshHealth(server)
        checking = false
    }

    static func title(_ s: ServerHealth.Source) -> LocalizedStringKey {
        switch s {
        case .gateway: return "Gateway"
        case .credentials: return "Credentials"
        case .location: return "Files / Finder location"
        case .transfers: return "Transfers"
        case .device: return "Device registration"
        case .shares: return "Shares"
        case .sync: return "Sync"
        }
    }
}

/// The health dot with its one-line title, linking to the full status page.
struct HealthSummaryRow: View {
    @EnvironmentObject private var model: ServersModel
    let server: ServerConfig

    var body: some View {
        let h = model.health[server.id]
        NavigationLink { HealthDetailView(server: server) } label: {
            LabeledContent {
                if let h, !h.issues.isEmpty { Text("\(h.issues.count)").foregroundStyle(.secondary) }
            } label: {
                Label { Text(HealthDot.title(h)) } icon: { HealthDot(health: h) }
            }
        }
    }
}
