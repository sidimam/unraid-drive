import SwiftUI
import UnraidGatewayKit

/// Sends a server and its secrets to an Apple TV showing a pairing code (encrypted with a key derived
/// from the code, through iCloud Key-Value Storage; the blob is deleted by the TV as soon as it is
/// read and expires after 15 minutes). 1.5.6: 8-character code, see `TVPairing`.
struct PairTVView: View {
    @EnvironmentObject private var model: ServersModel
    @Environment(\.dismiss) private var dismiss
    @State private var code = ""
    @State private var serverID: String = ""
    @State private var sendAll = true
    @State private var sent = false
    @State private var error: String?
    private let keychain = KeychainStore()

    private var candidates: [ServerConfig] { model.servers.filter { !$0.isDemo } }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("On the Apple TV open Unraid Drive: it shows an 8-character code. Enter it here and choose what to send. The credentials travel encrypted with the code; the TV connects through your unraid-gateway with your own permissions.")
                        .font(.footnote).foregroundStyle(.secondary)
                    TextField("Code shown on the TV", text: $code).font(.body.monospaced())
                        #if os(iOS) || os(visionOS)
                        .textInputAutocapitalization(.characters)
                        .keyboardType(.asciiCapable)
                        #endif
                        .autocorrectionDisabled()
                    if candidates.count > 1 {
                        Toggle("Send all servers (\(candidates.count))", isOn: $sendAll)
                    }
                    if candidates.count == 1 || !sendAll {
                        Picker("Server", selection: $serverID) { ForEach(candidates) { s in Text(s.name).tag(s.id) } }
                    }
                } header: { SectionTitle("Pair an Apple TV") } footer: {
                    if candidates.count > 1, sendAll { Text("The whole configuration goes to the TV in one go, like a restore: every server with its credentials and the shares you chose.").font(.footnote) }
                }
                if let error { Section { Label(error, systemImage: "exclamationmark.triangle").foregroundStyle(.red) } }
                if sent { Section { Label("Sent. The TV picks it up within a few seconds.", systemImage: "checkmark.circle.fill").foregroundStyle(.green) } }
            }
            .groupedFormStyle()
            .navigationTitle("Pair an Apple TV")
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Send") { send() }.disabled(!TVPairing.isValid(code) || candidates.isEmpty || (!(sendAll && candidates.count > 1) && serverID.isEmpty)) }
            }
            .onAppear { if serverID.isEmpty { serverID = candidates.first?.id ?? "" } }
        }
        .sheetFrame()
    }

    private func send() {
        let chosen: [ServerConfig] = (sendAll && candidates.count > 1) ? candidates : candidates.filter { $0.id == serverID }
        guard !chosen.isEmpty else { return }
        var items: [PairedServer] = []
        for server in chosen {
            let p = ServerStore().server(id: server.id) ?? server
            guard let key = p.apiKey ?? keychain.apiKey(for: server.id) else { error = String(localized: "The API key of \(server.name) is missing on this device."); return }
            let cf = p.cloudflare ?? keychain.cloudflareToken(for: server.id); let u = p.userCredentials ?? keychain.userCredentials(for: server.id)
            items.append(PairedServer(server: server, apiKey: key, cloudflare: cf, username: u?.username, password: u?.password))
        }
        let payload = PairingPayload(servers: items)
        do {
            let typed = TVPairing.normalize(code)
            let blob = try TVPairing.encrypt(payload, code: typed)
            let kvs = NSUbiquitousKeyValueStore.default
            kvs.set(blob, forKey: TVPairing.kvsKey(typed)); kvs.synchronize()
            sent = true; error = nil
        } catch { self.error = error.localizedDescription }
    }
}
