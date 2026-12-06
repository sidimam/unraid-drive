import Foundation
import CryptoKit
import Security

/// One server with its secrets, as sent to an Apple TV.
public struct PairedServer: Codable, Sendable {
    public var server: ServerConfig
    public var apiKey: String
    public var cloudflareClientID: String?
    public var cloudflareClientSecret: String?
    public var username: String?
    public var password: String?
    public init(server: ServerConfig, apiKey: String, cloudflare: CloudflareServiceToken?, username: String?, password: String?) {
        self.server = server; self.apiKey = apiKey
        cloudflareClientID = cloudflare?.clientID; cloudflareClientSecret = cloudflare?.clientSecret
        self.username = username; self.password = password
    }
    public var cloudflare: CloudflareServiceToken? {
        guard let id = cloudflareClientID, let secret = cloudflareClientSecret else { return nil }
        return CloudflareServiceToken(clientID: id, clientSecret: secret)
    }
}

/// Pairing an Apple TV without typing on the remote: the TV shows an 8-character code, the phone/Mac
/// encrypts the servers and their secrets and drops the blob in the iCloud Key-Value Store; the TV
/// picks it up, decrypts, stores and deletes it. The code never leaves the two screens.
///
/// 1.5.6 (security audit of 5 Dec 2026): until 1.5.5 the code had 6 digits, was part of the key name
/// (`tv.pair.<code>`) and the key came from it with a fixed salt, so anyone able to read the
/// Key-Value Store could decrypt the blob. Now: 8 characters from 32 (40 bits), the key name is a
/// slow hash of the code (`tv.pair2.<PBKDF2>`), the blob key is PBKDF2-SHA256 with a random salt
/// stored next to the ciphertext, and blobs expire after 15 minutes.
///
/// Build 30 sends **every** server in `servers`; the legacy single-server fields carry the first
/// one so a TV still on build ≤ 29 keeps working.
public struct PairingPayload: Codable, Sendable {
    public var server: ServerConfig
    public var apiKey: String
    public var cloudflareClientID: String?
    public var cloudflareClientSecret: String?
    public var username: String?
    public var password: String?
    /// All the servers of the sender (build 30+). Nil in blobs written by older apps.
    public var servers: [PairedServer]?

    public init(server: ServerConfig, apiKey: String, cloudflare: CloudflareServiceToken?, username: String?, password: String?) {
        self.init(servers: [PairedServer(server: server, apiKey: apiKey, cloudflare: cloudflare, username: username, password: password)])
    }

    /// `servers` must not be empty; the first one also fills the legacy fields.
    public init(servers: [PairedServer]) {
        let first = servers[0]
        server = first.server; apiKey = first.apiKey
        cloudflareClientID = first.cloudflareClientID; cloudflareClientSecret = first.cloudflareClientSecret
        username = first.username; password = first.password
        self.servers = servers
    }

    public var cloudflare: CloudflareServiceToken? {
        guard let id = cloudflareClientID, let secret = cloudflareClientSecret else { return nil }
        return CloudflareServiceToken(clientID: id, clientSecret: secret)
    }

    /// Every server carried by the payload (one for blobs from older apps).
    public var all: [PairedServer] {
        if let servers, !servers.isEmpty { return servers }
        return [PairedServer(server: server, apiKey: apiKey, cloudflare: cloudflare, username: username, password: password)]
    }
}

public enum TVPairing {
    public static let ttl: TimeInterval = 15 * 60
    static let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
    static let nameIterations: UInt32 = 100_000
    static let keyIterations: UInt32 = 200_000

    /// 8 characters from 32 unambiguous letters and digits (no 0/O, 1/I/L).
    public static func generateCode() -> String {
        var out = ""
        for _ in 0..<8 {
            var b: UInt8 = 0
            _ = SecRandomCopyBytes(kSecRandomDefault, 1, &b)
            out.append(alphabet[Int(b) % alphabet.count])   // 256 is a multiple of 32: no bias
        }
        return out
    }
    /// "ABCD-EFGH" for display.
    public static func formatted(_ code: String) -> String {
        let c = normalize(code)
        guard c.count == 8 else { return c }
        return String(c.prefix(4)) + "-" + String(c.suffix(4))
    }
    /// What the user typed, as a code: uppercase, letters and digits only (dash and spaces dropped).
    public static func normalize(_ code: String) -> String {
        code.uppercased().filter { $0.isLetter || $0.isNumber }
    }
    public static func isValid(_ code: String) -> Bool {
        let c = normalize(code)
        return c.count == 8 && c.allSatisfy { alphabet.contains($0) }
    }

    /// Key-Value Store key for a code: a slow hash, so the code cannot be read back from the name.
    public static func kvsKey(_ code: String) -> String {
        let salt = Data("unraid-drive-tv-pairing-name-v2".utf8)
        let key = (try? ConfigVault.deriveKey(password: normalize(code), salt: salt, iterations: nameIterations))
            .map { $0.withUnsafeBytes { Data($0) } } ?? Data()
        return "tv.pair2." + key.prefix(16).map { String(format: "%02x", $0) }.joined()
    }

    struct Blob: Codable { var v: Int; var salt: String; var box: String; var created: Date }

    public static func encrypt(_ payload: PairingPayload, code: String) throws -> Data {
        var salt = Data(count: 16)
        _ = salt.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, 16, $0.baseAddress!) }
        let key = try ConfigVault.deriveKey(password: normalize(code), salt: salt, iterations: keyIterations)
        let plain = try GatewayJSON.encoder.encode(payload)
        guard let combined = try AES.GCM.seal(plain, using: key).combined else { throw GatewayError.decoding("pairing: cannot seal") }
        return try GatewayJSON.encoder.encode(Blob(v: 2, salt: salt.base64EncodedString(), box: combined.base64EncodedString(), created: Date()))
    }

    public static func decrypt(_ data: Data, code: String) throws -> PairingPayload {
        let blob = try GatewayJSON.decoder.decode(Blob.self, from: data)
        guard blob.v == 2, Date().timeIntervalSince(blob.created) < ttl,
              let salt = Data(base64Encoded: blob.salt), let combined = Data(base64Encoded: blob.box) else { throw GatewayError.decoding("pairing: expired or invalid") }
        let key = try ConfigVault.deriveKey(password: normalize(code), salt: salt, iterations: keyIterations)
        let plain = try AES.GCM.open(AES.GCM.SealedBox(combined: combined), using: key)
        return try GatewayJSON.decoder.decode(PairingPayload.self, from: plain)
    }
}
