import SwiftUI
import LocalAuthentication
import UnraidGatewayKit

/// The row in Settings › iCloud for the configuration password (1.5.6): hidden while there is none
/// to show, a warning when this device needs it to open the encrypted copy in iCloud.
struct ConfigPasswordRow: View {
    @ObservedObject var cloud: CloudSync

    var body: some View {
        switch cloud.passwordState {
        case .notNeeded:
            EmptyView()
        case .ready:
            NavigationLink { ConfigPasswordView(cloud: cloud) } label: { Label("Configuration password", systemImage: "key.icloud") }
        case .missing, .wrong:
            NavigationLink { ConfigPasswordView(cloud: cloud) } label: {
                Label("Configuration password needed", systemImage: "exclamationmark.lock").foregroundStyle(.orange)
            }
        }
    }
}

/// Shows the configuration password after the device owner authenticates, or lets the user type it
/// on a device that does not have it (iCloud Keychain off, or not synced yet).
struct ConfigPasswordView: View {
    @ObservedObject var cloud: CloudSync
    @State private var revealed: String?
    @State private var typed = ""
    @State private var busy = false
    @State private var failed = false
    @State private var showInfo = false
    @State private var authError: String?

    var body: some View {
        Form {
            if cloud.passwordState == .ready {
                Section {
                    if let revealed {
                        Text(revealed).font(.body.monospaced()).textSelection(.enabled)
                        Button { copy(revealed) } label: { Label("Copy", systemImage: "doc.on.doc") }
                    } else {
                        Button { reveal() } label: { Label("Show the password", systemImage: "eye") }
                    }
                    if let authError { Label(authError, systemImage: "exclamationmark.triangle").foregroundStyle(.red) }
                }
            } else {
                Section {
                    SecureField("Password", text: $typed)
                        #if os(iOS) || os(visionOS)
                        .textInputAutocapitalization(.never)
                        #endif
                        .autocorrectionDisabled()
                    Button {
                        Task { busy = true; failed = !(await cloud.enterPassword(typed)); busy = false; if !failed { typed = "" } }
                    } label: { Label("Open the iCloud configuration", systemImage: "lock.open") }
                        .disabled(busy || typed.trimmingCharacters(in: .whitespaces).isEmpty)
                    if failed { Label("This password does not open the configuration saved in iCloud.", systemImage: "xmark.octagon").foregroundStyle(.red) }
                } header: { SectionTitle("Configuration password needed") }
            }
        }
        .groupedFormStyle()
        .navigationTitle("Configuration password")
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showInfo = true } label: { Label("Info", systemImage: "info.circle") }
                    .popover(isPresented: $showInfo) {
                        Text("The configuration in iCloud Drive › Unraid Drive is encrypted with this password, together with the credentials of every profile. It is kept in iCloud Keychain, end-to-end encrypted, so your devices open the configuration by themselves. Type it only on a device that does not have it, such as an Apple TV or a device without iCloud Keychain.")
                            .padding().frame(idealWidth: 360).presentationCompactAdaptation(.popover)
                    }
            }
        }
    }

    private func reveal() {
        let ctx = LAContext()
        var err: NSError?
        guard ctx.canEvaluatePolicy(.deviceOwnerAuthentication, error: &err) else {
            // No passcode set: nothing protects the device anyway, show it.
            revealed = cloud.revealPassword(); return
        }
        ctx.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: String(localized: "Show the configuration password")) { ok, e in
            DispatchQueue.main.async {
                if ok { revealed = cloud.revealPassword(); authError = nil } else { authError = e?.localizedDescription }
            }
        }
    }

    private func copy(_ s: String) {
        #if os(macOS)
        NSPasteboard.general.clearContents(); NSPasteboard.general.setString(s, forType: .string)
        #else
        UIPasteboard.general.setItems([[UIPasteboard.typeAutomatic: s]], options: [.expirationDate: Date().addingTimeInterval(120), .localOnly: true])
        #endif
    }
}
