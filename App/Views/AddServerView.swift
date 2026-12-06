import SwiftUI
import UnraidGatewayKit

struct AddServerView: View {
    @EnvironmentObject private var model: ServersModel
    @Environment(\.dismiss) private var dismiss
    /// When set, the view edits this server instead of creating a new one.
    var editing: ServerConfig? = nil
    @State private var name = ""
    @State private var urlText = ""
    @State private var apiKey = ""
    @State private var mode: Mode = .direct
    @State private var cfClientID = ""
    @State private var cfClientSecret = ""
    @State private var unraidUser = ""
    @State private var unraidPassword = ""
    @State private var busy = false
    @State private var error: String?
    @State private var result: LoginResponse?
    @State private var pickSharesFor: ServerConfig?
    @FocusState private var focusedField: Field?
    enum Field: Hashable { case name, url, apiKey, cfID, cfSecret, user, pass }

    enum Mode: String, CaseIterable, Identifiable {
        case direct, cloudflare
        var id: String { rawValue }
        var label: LocalizedStringKey { self == .direct ? "Direct" : "Cloudflare Access" }
    }

    private var url: URL? {
        var t = urlText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !t.isEmpty, !t.contains("://") { t = "https://" + t }
        guard let u = URL(string: t), let scheme = u.scheme, ["http", "https"].contains(scheme), u.host != nil else { return nil }
        return u
    }
    private var canConnect: Bool {
        url != nil && !apiKey.isEmpty && (mode == .direct || (!cfClientID.isEmpty && !cfClientSecret.isEmpty))
            && (unraidUser.isEmpty || !unraidPassword.isEmpty)
    }

    var body: some View {
        NavigationStack {
            Form {
                if editing != nil {
                    Section {
                        Label("Secrets are never shown back. Paste the API key again (and the service token, if any) to save.", systemImage: "info.circle")
                            .font(.callout)
                    }
                }
                Section(header: SectionTitle("Server")) {
                    TextField("Name", text: $name).wordsAutocapitalization()
                        .focused($focusedField, equals: .name).submitLabel(.next)
                        .onSubmit { focusedField = .url }
                    TextField("Gateway URL (https://nas.example.com)", text: $urlText)
                        .urlKeyboard().noAutocapitalization().autocorrectionDisabled()
                        .focused($focusedField, equals: .url).submitLabel(.next)
                        .onSubmit { focusedField = .apiKey }
                    if url?.scheme == "http" {
                        // 1.5.6 (security audit): plain http sends the API key unencrypted at sign-in.
                        Label("Not encrypted (http): use it only on your home network.", systemImage: "lock.open.trianglebadge.exclamationmark")
                            .font(.footnote).foregroundStyle(.orange)
                    }
                }
                Section {
                    SecretField(title: "Unraid API key", text: $apiKey)
                        .focused($focusedField, equals: .apiKey)
                } header: { SectionTitle("Authentication") } footer: {
                    Text("Create the key in Unraid under Settings › Management Access › API Keys. It is saved in the profile, synced with it through your iCloud, and sent only to your gateway.")
                }
                Section {
                    TextField("Unraid username", text: $unraidUser)
                        .noAutocapitalization().autocorrectionDisabled().textContentType(.username)
                        .focused($focusedField, equals: .user).submitLabel(.next).onSubmit { focusedField = .pass }
                    SecretField(title: "Unraid password", text: $unraidPassword)
                        .focused($focusedField, equals: .pass)
                } header: { SectionTitle("Unraid user (optional)") } footer: {
                    Text("With a user, the gateway applies that user's share permissions exactly as over SMB: only the shares the user may read appear, and read-only shares stay read-only. Leave empty to use the container mounts as they are. Some gateways require it.")
                }
                Section {
                    Picker("Connection", selection: $mode) {
                        ForEach(Mode.allCases) { Text($0.label).tag($0) }
                    }.pickerStyle(.segmented)
                    if mode == .cloudflare {
                        TextField("CF-Access-Client-Id", text: $cfClientID)
                            .noAutocapitalization().autocorrectionDisabled().font(.callout.monospaced())
                            .focused($focusedField, equals: .cfID)
                        SecretField(title: "CF-Access-Client-Secret", text: $cfClientSecret, monospaced: true)
                            .focused($focusedField, equals: .cfSecret)
                    }
                } header: { SectionTitle("Connection") } footer: {
                    if mode == .cloudflare {
                        Text("For gateways published through a Cloudflare Tunnel and protected by Zero Trust. Create a Service Token in Cloudflare Zero Trust › Access controls › Service credentials and add a policy with action Service Auth to the application. You can paste the lines exactly as Cloudflare shows them, labels included. The app sends the token with every request, like Unraid Deck.")
                    } else {
                        Text("Plain HTTPS to the gateway: a LAN address, a reverse proxy with a certificate, or a Cloudflare Tunnel hostname without Access.")
                    }
                }
                if let error {
                    Section { Label(error, systemImage: "exclamationmark.triangle").foregroundStyle(.red) }
                }
                if let result {
                    Section(header: SectionTitle("Connected")) {
                        LabeledContent("Identity", value: result.identity.name ?? "api key")
                        LabeledContent("Roles", value: (result.identity.roles ?? []).joined(separator: ", "))
                        if let u = result.user { LabeledContent("Unraid user", value: u) }
                        if let shares = result.shares, !shares.isEmpty {
                            LabeledContent("Shares", value: shares.keys.sorted().map { "\($0) (\(shares[$0]!))" }.joined(separator: ", "))
                        }
                        if result.readOnly { Label("Gateway is read-only", systemImage: "lock") }
                    }
                }
                if !model.hasDemo && editing == nil {
                    Section {
                        Button {
                            Task { await model.addDemo(); dismiss() }
                        } label: { Label("Try the demo server instead", systemImage: "sparkles") }
                    } footer: {
                        Text("No server yet? The demo adds sample shares that work offline, in this app and in the Files app.")
                    }
                }
            }
            .groupedFormStyle()
            .modifier(KeyboardDismissal())
            .onChange(of: cfClientID) { _, v in normaliseCloudflare(from: v, isSecretField: false) }
            .onChange(of: cfClientSecret) { _, v in normaliseCloudflare(from: v, isSecretField: true) }
            .onAppear {
                if let e = editing, name.isEmpty, urlText.isEmpty {
                    name = e.name; urlText = e.url.absoluteString
                    mode = e.accessMode == .cloudflareAccess ? .cloudflare : .direct
                    unraidUser = e.username ?? ""
                    // 1.5.3: the credentials are in the profile — editing shows them, no retyping.
                    apiKey = e.apiKey ?? ""
                    cfClientID = e.cloudflareClientID ?? ""; cfClientSecret = e.cloudflareClientSecret ?? ""
                    unraidPassword = e.password ?? ""
                }
            }
            .navigationTitle(editing == nil ? "Add server" : "Edit server")
            .inlineNavigationTitle()
            .navigationDestination(isPresented: Binding(get: { pickSharesFor != nil }, set: { if !$0 { pickSharesFor = nil } })) {
                if let s = pickSharesFor { SharesPickerView(server: s, onDone: { dismiss() }) }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(busy ? "Connecting…" : (editing == nil ? "Connect" : "Save")) { Task { await connect() } }
                        .disabled(busy || !canConnect)
                }
#if os(iOS)
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focusedField = nil }
                }
#endif
            }
            .interactiveDismissDisabled(busy)
        }
        .sheetFrame()
    }

    /// Accept whatever the user pasted from the Cloudflare dashboard: a bare value, a
    /// `CF-Access-Client-Id: …` line, or both lines at once, and put each part in its field.
    private func normaliseCloudflare(from text: String, isSecretField: Bool) {
        let lower = text.lowercased()
        guard text.contains(where: \.isNewline) || lower.contains("cf-access-client") else { return }
        let parsed = CloudflareServiceToken.parse(text)
        if let id = parsed.clientID { cfClientID = id } else if isSecretField == false { cfClientID = "" }
        if let secret = parsed.clientSecret { cfClientSecret = secret } else if isSecretField { cfClientSecret = "" }
    }

    private func connect() async {
        guard let url else { return }
        busy = true; error = nil
        defer { busy = false }
        // Pasted values often carry a trailing newline; a newline inside an HTTP header makes
        // URLSession refuse the request, which surfaces as "cannot reach the gateway".
        let clean: (String) -> String = { $0.trimmingCharacters(in: .whitespacesAndNewlines).filter { !$0.isNewline } }
        let token = mode == .cloudflare
            ? CloudflareServiceToken(clientID: clean(cfClientID), clientSecret: clean(cfClientSecret))
            : nil
        do {
            let finalName = name.isEmpty ? (url.host ?? "Unraid") : name
            let user: (username: String, password: String)? = unraidUser.trimmingCharacters(in: .whitespaces).isEmpty ? nil : (clean(unraidUser), unraidPassword.filter { !$0.isNewline })
            let login: LoginResponse
            if let editing {
                login = try await model.update(editing, name: finalName, url: url, apiKey: clean(apiKey), cloudflare: token, user: user)
            } else {
                login = try await model.add(name: finalName, url: url, apiKey: clean(apiKey), cloudflare: token, user: user)
            }
            result = login
            try? await Task.sleep(for: .milliseconds(600))
            if editing == nil, let added = model.servers.first(where: { $0.url == url && !$0.isDemo }) {
                // New server: let the user pick the shares to show before closing.
                pickSharesFor = added
            } else {
                dismiss()
            }
        } catch {
            self.error = error.localizedDescription
        }
    }
}


/// Scroll-to-dismiss is an iOS/iPadOS affordance; visionOS has no on-screen keyboard to dismiss.
private struct KeyboardDismissal: ViewModifier {
    func body(content: Content) -> some View {
#if os(visionOS)
        content
#else
        content.scrollDismissesKeyboard(.immediately)
#endif
    }
}
