import XCTest
@testable import UnraidGatewayKit

final class ConfigVaultTests: XCTestCase {
    private func profile() -> ServerConfig {
        var s = ServerConfig(name: "Unraid", url: URL(string: "https://unraid.example.com")!, accessMode: .cloudflareAccess)
        s.setCredentials(apiKey: "api-key-123", cloudflare: CloudflareServiceToken(clientID: "id.access", clientSecret: "secret-456"), user: ("simone", "pw"))
        return s
    }

    func testSealOpenRoundTripKeepsCredentials() throws {
        let pw = ConfigVault.generatePassword()
        let data = try ConfigVault.seal(.init(updatedBy: "test", servers: [profile()]), password: pw)
        let text = String(data: data, encoding: .utf8) ?? ""
        XCTAssertFalse(text.contains("api-key-123"), "the file must not contain credentials in clear")
        XCTAssertFalse(text.contains("unraid.example.com"), "nor the profile")
        XCTAssertTrue(ConfigVault.isVault(data))
        let out = try ConfigVault.open(data, password: pw)
        XCTAssertEqual(out.servers.first?.apiKey, "api-key-123")
        XCTAssertEqual(out.servers.first?.cloudflare?.clientSecret, "secret-456")
        XCTAssertEqual(out.servers.first?.password, "pw")
    }

    func testWrongPasswordFails() throws {
        let data = try ConfigVault.seal(.init(updatedBy: "test", servers: [profile()]), password: "abcdef-ghijkm-npqrst")
        XCTAssertThrowsError(try ConfigVault.open(data, password: "abcdef-ghijkm-npqrsu")) { XCTAssertEqual($0 as? ConfigVault.VaultError, .wrongPassword) }
    }

    func testTypedPasswordIgnoresCaseAndSpaces() throws {
        let data = try ConfigVault.seal(.init(updatedBy: "test", servers: [profile()]), password: "abcdef-ghijkm-npqrst")
        XCTAssertNoThrow(try ConfigVault.open(data, password: " ABCDEF-ghijkm-NPQRST "))
    }

    func testTamperedFileFails() throws {
        var data = try ConfigVault.seal(.init(updatedBy: "test", servers: [profile()]), password: "abcdef-ghijkm-npqrst")
        let i = data.count / 2; data[i] = data[i] == UInt8(ascii: "A") ? UInt8(ascii: "B") : UInt8(ascii: "A")
        XCTAssertThrowsError(try ConfigVault.open(data, password: "abcdef-ghijkm-npqrst"))
    }

    func testNotAVault() {
        XCTAssertFalse(ConfigVault.isVault(Data("{\"servers\":[]}".utf8)))
        XCTAssertThrowsError(try ConfigVault.open(Data("hello".utf8), password: "x")) { XCTAssertEqual($0 as? ConfigVault.VaultError, .notAVault) }
    }

    func testGeneratedPasswordFormat() {
        let pw = ConfigVault.generatePassword()
        XCTAssertEqual(pw.count, 20)
        XCTAssertEqual(pw.split(separator: "-").count, 3)
        XCTAssertTrue(pw.allSatisfy { "abcdefghijkmnpqrstuvwxyz23456789-".contains($0) })
        XCTAssertNotEqual(pw, ConfigVault.generatePassword())
    }
}

final class TVPairingTests: XCTestCase {
    private func payload() -> PairingPayload {
        let s = ServerConfig(name: "Unraid", url: URL(string: "https://unraid.example.com")!)
        return PairingPayload(servers: [PairedServer(server: s, apiKey: "api-key-123", cloudflare: nil, username: nil, password: nil)])
    }

    func testCodeFormat() {
        let c = TVPairing.generateCode()
        XCTAssertEqual(c.count, 8)
        XCTAssertTrue(TVPairing.isValid(c))
        XCTAssertEqual(TVPairing.formatted(c).count, 9)
        XCTAssertTrue(TVPairing.isValid(TVPairing.formatted(c).lowercased()), "typed in lowercase with the dash")
        XCTAssertFalse(TVPairing.isValid("123456"))
    }

    func testKeyNameDoesNotRevealTheCode() {
        let c = "ABCD2345"
        let k = TVPairing.kvsKey(c)
        XCTAssertTrue(k.hasPrefix("tv.pair2."))
        XCTAssertFalse(k.uppercased().contains(c))
        XCTAssertEqual(k, TVPairing.kvsKey("abcd-2345"), "same name for the typed form")
    }

    func testRoundTripAndWrongCode() throws {
        let blob = try TVPairing.encrypt(payload(), code: "ABCD2345")
        XCTAssertFalse((String(data: blob, encoding: .utf8) ?? "").contains("api-key-123"))
        XCTAssertEqual(try TVPairing.decrypt(blob, code: "abcd-2345").servers?.first?.apiKey, "api-key-123")
        XCTAssertThrowsError(try TVPairing.decrypt(blob, code: "ABCD2346"))
    }
}

final class SystemInfoMemoryTests: XCTestCase {
    /// The NAS on 7 Dec 2026: Unraid's used = total − free (64.9 GB), available 50.1 GB, dashboard 25 %.
    func testInUseIsTotalMinusAvailable() throws {
        let json = #"{"metrics":{"memory":{"used":64875671552,"total":66775457792,"available":50058665984}}}"#
        let info = try JSONDecoder().decode(SystemInfo.self, from: Data(json.utf8))
        XCTAssertEqual(info.metrics?.memory?.inUse, 66775457792 - 50058665984)
    }
    func testInUseFallsBackToUsed() {
        XCTAssertEqual(SystemInfo.Metrics.Memory(used: 10, total: 100).inUse, 10)
        XCTAssertEqual(SystemInfo.Metrics.Memory(used: 10, total: 100, available: 200).inUse, 10)
    }
}
