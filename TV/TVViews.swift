import SwiftUI
import AVKit
import UnraidGatewayKit

// MARK: - Root

struct TVRootView: View {
    @EnvironmentObject private var model: TVModel
    /// Debug: `-tvOpen <path>` opens that folder of the demo server directly (screenshots).
    private var debugPath: String? {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-tvOpen"), a.count > i + 1 { return a[i + 1] }
        #endif
        return nil
    }
    /// Debug: `-tvPlayURL <url>` opens the mpv player on any URL (no gateway needed).
    private var debugPlayURL: URL? {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-tvPlayURL"), a.count > i + 1 { return URL(string: a[i + 1]) }
        #endif
        return nil
    }
    /// Debug: `-tvOpenFile <path>` opens that demo file in its viewer directly.
    private var debugFile: String? {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-tvOpenFile"), a.count > i + 1 { return a[i + 1] }
        #endif
        return nil
    }
    /// Debug: `-tvDiagnostics` opens the demo server's Diagnostics screen directly.
    private var debugDiagnostics: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-tvDiagnostics")
        #else
        return false
        #endif
    }
    /// Debug: `-tvDashboard` opens the demo server's dashboard directly.
    private var debugDashboard: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-tvDashboard")
        #else
        return false
        #endif
    }
    var body: some View {
        NavigationStack {
            if let u = debugPlayURL { TVMPVDebugPlayer(url: u) }
            else if let f = debugFile, let demo = model.servers.first(where: \.isDemo) {
                TVFileOpener(server: demo, entry: FSEntry(name: (f as NSString).lastPathComponent, path: f, type: .file, size: 0, mtime: Date(), etag: ""))
            }
            else if let p = debugPath, let demo = model.servers.first(where: \.isDemo) { TVBrowserView(server: demo, path: p, title: (p as NSString).lastPathComponent.isEmpty ? demo.name : (p as NSString).lastPathComponent) }
            else if debugDashboard, let demo = model.servers.first(where: \.isDemo) { TVDashboardView(server: demo) }
            else if debugDiagnostics, let demo = model.servers.first(where: \.isDemo) { TVDiagnosticsView(server: demo) }
            // Build 42: with a server configured the TV opens straight on its shares; the gear in the
            // explorer header leads to the settings (servers, dashboard, shares, diagnostics).
            else if let cur = model.current { TVBrowserView(server: cur, path: "/", title: cur.name).id(cur.id) } else { TVPairView() }
        }
    }
}

struct TVPillButtonStyle: ButtonStyle {
    @Environment(\.isFocused) private var focused
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(.horizontal, 32).padding(.vertical, 16)
            .background(focused ? AnyShapeStyle(.tint) : AnyShapeStyle(.regularMaterial), in: Capsule())
            .foregroundStyle(focused ? Color.white : Color.primary)
            .scaleEffect(focused ? 1.06 : 1)
            .animation(.easeOut(duration: 0.15), value: focused)
    }
}

/// Header buttons on the TV show only their symbol (a caption next to every icon cluttered the
/// screen); the name appears under the icon after the focus has rested on it for a moment, the
/// way tvOS itself reveals labels, and VoiceOver always reads it.
struct TVIconLabel: View {
    @Environment(\.isFocused) private var focused
    @State private var showCaption = false
    let title: LocalizedStringKey
    let systemImage: String
    init(_ title: LocalizedStringKey, systemImage: String) { self.title = title; self.systemImage = systemImage }

    var body: some View {
        Image(systemName: systemImage)
            .font(.title3.weight(.semibold))
            .frame(width: 40, height: 40)
            .accessibilityLabel(Text(title))
            .overlay(alignment: .top) {
                if showCaption {
                    Text(title)
                        .font(.caption)
                        .lineLimit(1)
                        .fixedSize()
                        .padding(.horizontal, 14).padding(.vertical, 6)
                        .background(.regularMaterial, in: Capsule())
                        .foregroundStyle(.primary)
                        .offset(y: 58)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                        .allowsHitTesting(false)
                }
            }
            .task(id: focused) {
                guard focused else { withAnimation(.easeOut(duration: 0.12)) { showCaption = false }; return }
                try? await Task.sleep(for: .milliseconds(650))
                guard !Task.isCancelled, focused else { return }
                withAnimation(.spring(duration: 0.3)) { showCaption = true }
            }
    }
}

/// Round, icon-only button for the explorer header (pairs with `TVIconLabel`).
struct TVIconButtonStyle: ButtonStyle {
    @Environment(\.isFocused) private var focused
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(10)
            .background(focused ? AnyShapeStyle(.tint) : AnyShapeStyle(.regularMaterial), in: Circle())
            .foregroundStyle(focused ? Color.white : Color.primary)
            .scaleEffect(focused ? 1.12 : 1)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .animation(.easeOut(duration: 0.15), value: focused)
    }
}

// MARK: - Pairing

/// Shows an 8-character code; the phone/Mac app sends the server and its secrets, encrypted with a
/// key derived from the code, through iCloud Key-Value Storage. Nothing to type on the remote.
struct TVPairView: View {
    @EnvironmentObject private var model: TVModel
    @Environment(\.dismiss) private var dismiss
    @State private var code = TVPairing.generateCode()
    @State private var status: LocalizedStringKey = "Waiting for your other device…"
    @State private var done = false
    @State private var paired: [ServerConfig] = []
    /// Key-Value Store key of the current code (a slow hash: computed once per code).
    @State private var codeKey = ""
    @State private var configPassword = ""
    @State private var passwordFailed = false
    private let kvs = NSUbiquitousKeyValueStore.default

    var body: some View {
        if paired.count == 1, let one = paired.first {
            // Right after pairing one server: choose the shares to show on this TV (the phone's choice is the start).
            VStack(spacing: 20) {
                TVSharesView(server: one)
                Button("Done") { dismiss() }.buttonStyle(TVPillButtonStyle()).padding(.bottom, 40)
            }
        } else if paired.count > 1 {
            VStack(spacing: 24) {
                Image(systemName: "checkmark.circle.fill").font(.largeTitle).imageScale(.large).foregroundStyle(.green)
                Text("Configuration restored: \(paired.count) servers").font(.title)
                Text(paired.map(\.name).joined(separator: " · ")).foregroundStyle(.secondary)
                Text("Every server keeps the shares chosen on your other device; change them any time from the server's page, Shares to show.")
                    .multilineTextAlignment(.center).foregroundStyle(.secondary).frame(maxWidth: 900)
                Button("Done") { dismiss() }.buttonStyle(TVPillButtonStyle())
            }.padding(60)
        } else {
            pairingView
        }
    }

    /// Servers saved in iCloud by the other devices that this TV does not have yet.
    private var waitingInCloud: [ServerConfig] { model.cloudServersMissingHere }

    private var pairingView: some View {
        VStack(spacing: 28) {
            Image(systemName: waitingInCloud.isEmpty ? "appletv" : "icloud.and.arrow.down").font(.largeTitle).imageScale(.large).foregroundStyle(.tint)
            if waitingInCloud.isEmpty {
                Text("Add a server from another device").font(.title)
                Text("Open Unraid Drive on your iPhone, iPad or Mac, go to Settings › Pair an Apple TV and enter this code. The server and its credentials arrive here encrypted with the code; the TV then connects through your unraid-gateway with your own permissions.")
                    .multilineTextAlignment(.center).foregroundStyle(.secondary).frame(maxWidth: 900)
            } else {
                Text("Configuration found in iCloud: \(waitingInCloud.count) server(s)").font(.title)
                Text(waitingInCloud.map(\.name).joined(separator: " · ")).font(.title3).foregroundStyle(.tint)
                if model.cloudServersReady.isEmpty, model.vaultLocked {
                    Text("The configuration in iCloud is encrypted. Type its password, shown on your iPhone, iPad or Mac in Settings › iCloud › Configuration password, or enter this code there in Settings › Pair an Apple TV.")
                        .multilineTextAlignment(.center).foregroundStyle(.secondary).frame(maxWidth: 900)
                    SecureField("Configuration password", text: $configPassword).frame(maxWidth: 700)
                    Button("Open the iCloud configuration") { passwordFailed = !model.enterPassword(configPassword) }
                        .buttonStyle(TVPillButtonStyle()).disabled(configPassword.isEmpty)
                    if passwordFailed { Label("This password does not open the configuration saved in iCloud.", systemImage: "xmark.octagon").foregroundStyle(.red) }
                } else if model.cloudServersReady.isEmpty {
                    Text("These profiles were saved by an older version of Unraid Drive, without their credentials. Update Unraid Drive on your iPhone, iPad or Mac and open it once, or go there to Settings › Pair an Apple TV and enter this code.")
                        .multilineTextAlignment(.center).foregroundStyle(.secondary).frame(maxWidth: 900)
                } else {
                    Text("The profiles arrive complete with their credentials and this Apple TV registers itself on each gateway.")
                        .multilineTextAlignment(.center).foregroundStyle(.secondary).frame(maxWidth: 900)
                    Button("Use the iCloud configuration") {
                        let adopted = model.adoptFromCloud()
                        done = true; status = "Added from iCloud: \(adopted.map(\.name).joined(separator: ", "))"
                        paired = adopted.map { model.current($0) }
                    }
                    .buttonStyle(TVPillButtonStyle())
                }
            }
            Text(TVPairing.formatted(code))
                .font(.system(.largeTitle, design: .monospaced).weight(.bold)).foregroundStyle(.tint)
            Label(status, systemImage: done ? "checkmark.circle.fill" : "hourglass").foregroundStyle(done ? .green : .secondary)
            HStack {
                Button("New code") { code = TVPairing.generateCode() }
                if !model.servers.contains(where: \.isDemo) { Button("Try the demo instead") { model.addDemo(); dismiss() } }
            }
            .buttonStyle(TVPillButtonStyle())
        }
        .padding(60)
        .task(id: code) { codeKey = TVPairing.kvsKey(code) }
        .task { await poll() }
        .onReceive(NotificationCenter.default.publisher(for: NSUbiquitousKeyValueStore.didChangeExternallyNotification)) { _ in check() }
    }

    private func poll() async {
        while !Task.isCancelled && !done {
            kvs.synchronize(); check()
            try? await Task.sleep(for: .seconds(3))
        }
    }

    private func check() {
        guard !done, !codeKey.isEmpty, let data = kvs.data(forKey: codeKey) else { return }
        do {
            let payload = try TVPairing.decrypt(data, code: code)
            let adopted = try model.adopt(payload)
            kvs.removeObject(forKey: codeKey); kvs.synchronize()
            done = true; status = "Paired: \(adopted.map(\.name).joined(separator: ", "))"
            paired = adopted.map { model.current($0) }
        } catch {
            status = "Received data could not be decrypted. Check the code and try again."
        }
    }
}

// MARK: - Server row / settings

/// A list row whose texts stay readable when tvOS paints the focused row white: the system only
/// recolours `.primary`, and a global tint used to leave the label white on white.
struct TVServerRow: View {
    @Environment(\.isFocused) private var focused
    let server: ServerConfig
    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: server.isDemo ? "sparkles" : "externaldrive.connected.to.line.below").font(.title2).frame(width: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text(server.name).font(.headline)
                (server.isDemo ? Text("Sample data, offline") : Text(verbatim: (server.username.map { "\($0) · " } ?? "") + (server.url.host ?? "")))
                    .font(.caption).opacity(0.7)
            }
            Spacer()
        }
        .foregroundStyle(focused ? Color.black : Color.white)
    }
}

/// Behind the gear of the explorer (build 42: the TV's single settings screen): this server's
/// dashboard, shares to show and diagnostics, the list of servers to switch between, pairing, removal.
struct TVServerHome: View {
    @EnvironmentObject private var model: TVModel
    @Environment(\.dismiss) private var dismiss
    let server: ServerConfig
    @State private var confirmRemove = false
    var body: some View {
        List {
            Section {
                NavigationLink { TVDashboardView(server: server) } label: { TVMenuRow(title: "Dashboard", symbol: "gauge.with.dots.needle.33percent") }
                NavigationLink { TVSharesView(server: server) } label: { TVMenuRow(title: "Shares to show", symbol: "externaldrive.badge.checkmark") }
                NavigationLink { TVDiagnosticsView(server: server) } label: { TVMenuRow(title: "Diagnostics and log", symbol: "waveform.path.ecg") }
            }
            Section {
                ForEach(model.servers) { s in
                    Button { model.select(s); dismiss() } label: {
                        HStack { TVServerRow(server: s); if s.id == model.current?.id { Image(systemName: "checkmark").foregroundStyle(.secondary) } }
                    }
                }
                NavigationLink { TVPairView() } label: { TVMenuRow(title: "Pair with iPhone, iPad or Mac", symbol: "qrcode") }
                if !model.servers.contains(where: \.isDemo) { Button { model.addDemo() } label: { TVMenuRow(title: "Try the demo", symbol: "sparkles") } }
            } header: { Text("Servers") } footer: { Text("The selected server opens when Unraid Drive starts on this TV.") }
            Section {
                Button(role: .destructive) { confirmRemove = true } label: { TVMenuRow(title: "Remove this server from the TV", symbol: "trash", destructive: true) }
                    .confirmationDialog("Remove \(server.name)?", isPresented: $confirmRemove) { Button("Remove", role: .destructive) { model.remove(server); dismiss() } }
            }
        }
        .navigationTitle(Text("Settings") + Text(verbatim: " · \(server.name)"))
    }
}

struct TVMenuRow: View {
    @Environment(\.isFocused) private var focused
    let title: LocalizedStringKey
    let symbol: String
    var destructive = false
    var body: some View {
        Label(title, systemImage: symbol)
            .foregroundStyle(focused ? Color.black : (destructive ? Color.red : Color.white))
    }
}

// MARK: - Shares to show

struct TVSharesView: View {
    @EnvironmentObject private var model: TVModel
    let server: ServerConfig
    @State private var shares: [String] = []
    @State private var error: String?
    @State private var loading = true
    private var current: ServerConfig { model.current(server) }
    private var allSelected: Bool { current.selectedShares == nil }

    var body: some View {
        List {
            Section {
                Toggle("All shares", isOn: Binding(get: { allSelected }, set: { on in model.setSelectedShares(server, on ? nil : shares) }))
                if loading { HStack { ProgressView(); Text("Loading shares…") } }
                else if let error { Label(error, systemImage: "exclamationmark.triangle").foregroundStyle(.red) }
                else if shares.isEmpty { Text("No shares are visible for this user.").foregroundStyle(.secondary) }
                ForEach(shares, id: \.self) { share in
                    Toggle(isOn: Binding(get: { current.showsShare(share) }, set: { on in toggle(share, on) })) { Label(share, systemImage: "externaldrive") }
                        .disabled(allSelected)
                }
            } footer: { Text("Only the selected shares are shown on this TV. Your Unraid user's permissions still apply on the gateway.") }
        }
        .navigationTitle("Shares to show")
        .task { await load() }
    }

    private func toggle(_ share: String, _ on: Bool) {
        var selected = current.selectedShares ?? shares
        selected.removeAll { $0.lowercased() == share.lowercased() }
        if on { selected.append(share) }
        model.setSelectedShares(server, shares.filter { s in selected.contains { $0.lowercased() == s.lowercased() } })
    }

    private func load() async {
        guard let c = model.client(for: server) else { error = String(localized: "Credentials for this server are missing on the TV. Pair it again from your iPhone, iPad or Mac."); loading = false; return }
        do {
            let listed = try await c.list("/").entries.filter(\.isDirectory).map(\.name)
            let stale = (current.selectedShares ?? []).filter { s in !listed.contains { $0.lowercased() == s.lowercased() } }
            shares = listed + stale; error = nil
        } catch { self.error = error.localizedDescription }
        loading = false
    }
}

// MARK: - Player / viewer

/// Debug-only: the mpv player on an arbitrary URL.
struct TVMPVDebugPlayer: View {
    let url: URL
    @State private var buffering = true
    @State private var error: String?
    @State private var position: Double = 0
    var body: some View {
        ZStack {
            MPVPlayerRepresentable(url: url, onBuffering: { buffering = $0 }, onProgress: { position = $0; _ = $1 }, onEnd: {}, onError: { error = $0 }).ignoresSafeArea()
            VStack { Spacer(); Text(error ?? (buffering ? "buffering…" : String(format: "%.1f s", position))).padding(8).background(.black.opacity(0.5)).padding(40) }
        }
    }
}

struct TVPlayerView: View {
    @EnvironmentObject private var model: TVModel
    @Environment(\.dismiss) private var dismiss
    let server: ServerConfig
    let entry: FSEntry
    @State private var player: AVPlayer?
    @State private var error: String?
    @State private var useMPV = false

    var body: some View {
        ZStack {
            if useMPV { TVMPVPlayerView(server: server, entry: entry) }
            else if let player { VideoPlayer(player: player).ignoresSafeArea() }
            else if let error {
                VStack(spacing: 24) {
                    ContentUnavailableView("Cannot play this file", systemImage: "play.slash", description: Text(error))
                    Button { player?.pause(); player = nil; useMPV = true } label: { Label("Play with the built-in mpv player", systemImage: "play.rectangle") }
                        .buttonStyle(TVPillButtonStyle())
                }
            }
            else { ProgressView() }
        }
        .task {
            guard let c = model.client(for: server) else { error = String(localized: "Credentials for this server are missing on the TV. Pair it again from your iPhone, iPad or Mac."); return }
            do {
                let req = try await c.mediaRequest(entry.path)
                // A media ticket carries its own signature: the stream keeps working after the session
                // token expires (long films, pauses). Headers stay for Cloudflare Access.
                let streamURL = (try? await c.mediaTicketURL(entry.path)) ?? req.url!
                let asset = AVURLAsset(url: streamURL, options: ["AVURLAssetHTTPHeaderFieldsKey": req.allHTTPHeaderFields ?? [:]])
                let item = AVPlayerItem(asset: asset)
                let p = AVPlayer(playerItem: item); player = p; p.play()
                // The system player gives up on codecs it does not know: hand over to mpv.
                for await status in item.publisher(for: \.status).values where status == .failed {
                    error = item.error?.localizedDescription ?? String(localized: "The system player cannot decode this file.")
                    player = nil
                    break
                }
            } catch { self.error = error.localizedDescription }
        }
        .onDisappear { player?.pause() }
    }
}

/// libmpv player for everything AVFoundation cannot play. Streams the gateway URL with the app's own
/// headers (mpv's http-header-fields), so Cloudflare Access and the bearer token keep working.
struct TVMPVPlayerView: View {
    @EnvironmentObject private var model: TVModel
    @Environment(\.dismiss) private var dismiss
    let server: ServerConfig
    let entry: FSEntry
    @State private var url: URL?
    @State private var headers: [String: String] = [:]
    @State private var error: String?
    @State private var buffering = true
    @State private var position: Double = 0
    @State private var duration: Double = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let url {
                MPVPlayerRepresentable(url: url, headers: headers,
                                       onBuffering: { buffering = $0 },
                                       onProgress: { position = $0; duration = $1 },
                                       onEnd: { dismiss() },
                                       onError: { error = $0 })
                    .ignoresSafeArea()
            }
            if let error {
                ContentUnavailableView("Cannot play this file", systemImage: "play.slash", description: Text(error))
            } else if buffering {
                VStack(spacing: 16) { ProgressView().scaleEffect(1.5); Text(entry.name).foregroundStyle(.secondary) }
            }
            if error == nil, duration > 0 {
                VStack {
                    Spacer()
                    HStack {
                        Text(Self.clock(position)).monospacedDigit()
                        ProgressView(value: min(max(position / duration, 0), 1)).tint(.white)
                        Text(Self.clock(duration)).monospacedDigit()
                    }
                    .font(.caption).foregroundStyle(.white.opacity(buffering ? 0.9 : 0.35))
                    .padding(.horizontal, 80).padding(.bottom, 40)
                }
            }
        }
        .task {
            guard let c = model.client(for: server) else { error = String(localized: "Credentials for this server are missing on the TV. Pair it again from your iPhone, iPad or Mac."); return }
            // mpv sends the same headers as the app (bearer token, Cloudflare Access service token).
            // Before starting it, fetch the first byte with those headers: mpv only reports
            // "unrecognized file format" when a login page or a JSON error answers instead of the file,
            // so the real cause is shown here. The stream itself uses a media ticket (gateway 0.6+),
            // which does not expire with the session token.
            do {
                let req = try await c.mediaRequest(entry.path)
                if let problem = await c.mediaPreflight(req) { error = problem; return }
                headers = req.allHTTPHeaderFields ?? [:]
                url = (try? await c.mediaTicketURL(entry.path)) ?? req.url
            } catch { self.error = error.localizedDescription }
        }
    }

    static func clock(_ t: Double) -> String {
        let s = Int(t.rounded()); return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60) : String(format: "%d:%02d", s / 60, s % 60)
    }
}

struct TVImageView: View {
    @EnvironmentObject private var model: TVModel
    @Environment(\.dismiss) private var dismiss
    let server: ServerConfig
    let entry: FSEntry
    @State private var image: UIImage?
    @State private var error: String?
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let image { Image(uiImage: image).resizable().scaledToFit().ignoresSafeArea() }
            else if let error { ContentUnavailableView("Cannot show this image", systemImage: "photo", description: Text(error)) }
            else { ProgressView() }
        }
        .onPlayPauseCommand { dismiss() }
        .onExitCommand { dismiss() }
        .task {
            guard let c = model.client(for: server) else { error = String(localized: "Credentials for this server are missing on the TV. Pair it again from your iPhone, iPad or Mac."); return }
            let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            do { _ = try await c.download(entry.path, to: tmp); image = UIImage(contentsOfFile: tmp.path); try? FileManager.default.removeItem(at: tmp); if image == nil { error = String(localized: "Unsupported image format.") } }
            catch { self.error = error.localizedDescription }
        }
    }
}

// MARK: - Dashboard

struct TVDashboardView: View {
    @EnvironmentObject private var model: TVModel
    let server: ServerConfig
    @State private var d: Dashboard?
    @State private var health: HealthResponse?
    @State private var healthError: String?
    @State private var error: String?
    @State private var assessment: ServerHealth?
    private static func isGateway(_ c: Dashboard.Container) -> Bool {
        ([c.image ?? ""] + c.names).joined(separator: " ").lowercased().contains("unraid-gateway")
    }
    var body: some View {
        Group {
            if let d {
                List {
                    Section {
                        HStack(spacing: 16) {
                            Circle().fill(assessment.map { $0.level == .ok ? Color.green : ($0.level == .warning ? Color.yellow : Color.red) } ?? Color.gray).frame(width: 18, height: 18)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(assessment.map { $0.level == .ok ? "All fine" : ($0.level == .warning ? "Warnings" : "Problems") } ?? "Checking…")
                                if let a = assessment, a.level == .ok { Text("Gateway and credentials look fine.").font(.caption).opacity(0.75) }
                            }
                        }
                        if let a = assessment {
                            ForEach(a.issues) { issue in
                                HStack(alignment: .top, spacing: 16) {
                                    Image(systemName: issue.level == .error ? "exclamationmark.octagon.fill" : "exclamationmark.triangle.fill")
                                        .foregroundStyle(issue.level == .error ? .red : .orange)
                                    Text(issue.detail).font(.caption)
                                }
                            }
                        }
                        NavigationLink { TVSystemInfoView(server: server) } label: { TVMenuRow(title: "System information", symbol: "info.circle") }
                    }
                    Section("unraid-gateway") {
                        LabeledContent("Server URL", value: server.url.host ?? server.url.absoluteString)
                        if let health { LabeledContent("Gateway version", value: health.version ?? "—") }
                        else if let healthError { LabeledContent("Gateway version", value: healthError) }
                        let containers = (d.docker?.containers ?? []).filter { Self.isGateway($0) }
                        if containers.isEmpty {
                            LabeledContent("Container", value: String(localized: "not found in Docker"))
                        } else {
                            ForEach(containers) { c in
                                LabeledContent(c.displayName) {
                                    HStack(spacing: 10) {
                                        Circle().fill(c.state == "RUNNING" ? Color.green : (c.state == "PAUSED" ? Color.orange : Color.gray)).frame(width: 14, height: 14)
                                        Text(c.state.capitalized)
                                        if c.isUpdateAvailable == true { Image(systemName: "arrow.down.circle") }
                                    }
                                }
                                if let img = c.image { LabeledContent("Image", value: img) }
                            }
                        }
                    }
                    Section("System") {
                        LabeledContent("Hostname", value: d.info?.os?.hostname ?? "—")
                        LabeledContent("Unraid", value: d.info?.os?.release ?? "—")
                        if let p = d.metrics?.cpu?.percentTotal { LabeledContent("CPU load", value: String(format: "%.0f %%", p)) }
                        if let p = d.metrics?.memory?.percentTotal { LabeledContent("Memory", value: String(format: "%.0f %%", p)) }
                    }
                    if let arr = d.array {
                        Section("Array") {
                            LabeledContent("State", value: arr.state)
                            if let b = d.arrayBytes {
                                LabeledContent("Used", value: ByteCountFormatter.string(fromByteCount: b.used, countStyle: .binary) + " / " + ByteCountFormatter.string(fromByteCount: b.total, countStyle: .binary))
                            }
                            if let p = arr.parityCheckStatus, p.running == true { LabeledContent("Parity check", value: "\(p.progress ?? 0) %") }
                        }
                    }
                }
            } else if let error { ContentUnavailableView("Dashboard unavailable", systemImage: "exclamationmark.triangle", description: Text(error)) }
            else { ProgressView() }
        }
        .navigationTitle("Dashboard")
        .task {
            guard let c = model.client(for: server) else { error = String(localized: "Credentials for this server are missing on the TV. Pair it again from your iPhone, iPad or Mac."); return }
            do { health = try await c.health() } catch { healthError = error.localizedDescription; assessment = .unreachable(error.localizedDescription) }
            if assessment == nil {
                // Build 44: only the gateway's own checks colour the dot; Unraid's state is information below.
                if let g = try? await c.gatewayHealth() { assessment = .from(g.issues) } else { assessment = .fine }
            }
            do {
                let dash = try await c.graphQL(Dashboard.query, as: Dashboard.self); d = dash
            } catch { self.error = error.localizedDescription }
        }
    }
}

/// System information on the TV (build 42): the same query as the other devices, as a plain list.
struct TVSystemInfoView: View {
    @EnvironmentObject private var model: TVModel
    let server: ServerConfig
    @State private var info: SystemInfo?
    @State private var error: String?
    private func bytes(_ n: Int64) -> String { ByteCountFormatter.string(fromByteCount: n, countStyle: .binary) }
    var body: some View {
        Group {
            if let i = info {
                List {
                    if let os = i.info?.os {
                        Section("Operating system") {
                            LabeledContent("Hostname", value: os.fqdn ?? os.hostname ?? "—")
                            LabeledContent("Unraid", value: [os.distro, os.release].compactMap { $0 }.joined(separator: " "))
                            LabeledContent("Kernel", value: os.kernel ?? "—")
                            if let boot = i.bootDate { LabeledContent("Up since", value: boot.formatted(date: .abbreviated, time: .shortened)) }
                        }
                    }
                    if let cpu = i.info?.cpu {
                        Section("Processor") {
                            LabeledContent("Model", value: [cpu.manufacturer, cpu.brand].compactMap { $0 }.joined(separator: " "))
                            if let c = cpu.cores, let t = cpu.threads { LabeledContent("Cores / threads", value: "\(c) / \(t)") }
                            if let s = cpu.speed { LabeledContent("Clock", value: cpu.speedmax.map { String(format: "%.2f – %.2f GHz", s, $0) } ?? String(format: "%.2f GHz", s)) }
                        }
                    }
                    Section("Memory") {
                        if let total = i.installedMemory { LabeledContent("Installed", value: bytes(total)) }
                        if let m = i.metrics?.memory, let used = m.inUse, let total = m.total { LabeledContent("In use", value: bytes(used) + " / " + bytes(total)) }
                    }
                    if let b = i.info?.baseboard { Section("Mainboard") { LabeledContent("Model", value: [b.manufacturer, b.model].compactMap { $0 }.joined(separator: " ")) } }
                    if let v = i.info?.versions?.core { Section("Versions") { LabeledContent("Unraid", value: v.unraid ?? "—"); LabeledContent("Unraid API", value: v.api ?? "—") } }
                    let nics = (i.info?.networkInterfaces ?? []).filter(\.isRelevant)
                    if !nics.isEmpty { Section("Network") { ForEach(nics) { n in LabeledContent(n.name, value: [n.ipAddress, n.speed.map { "\($0) Mb/s" }].compactMap { $0 }.joined(separator: " · ")) } } }
                }
            } else if let error { ContentUnavailableView("System information unavailable", systemImage: "exclamationmark.triangle", description: Text(error)) }
            else { ProgressView() }
        }
        .navigationTitle("System information")
        .task {
            guard let c = model.client(for: server) else { error = String(localized: "Credentials for this server are missing on the TV. Pair it again from your iPhone, iPad or Mac."); return }
            if server.isDemo { error = String(localized: "The demo server has no hardware to describe."); return }
            do { info = try await c.graphQL(SystemInfo.query, as: SystemInfo.self) } catch { self.error = error.localizedDescription }
        }
    }
}
