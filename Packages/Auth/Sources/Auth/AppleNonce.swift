import CryptoKit
import Foundation
import Security

/// One-time value that binds an Apple identity token to this sign-in attempt (replay protection).
/// The SHA-256 `hashed` value goes to Apple; the `raw` value goes to our backend, which compares both.
public struct AppleNonce: Sendable, Equatable {
    /// 64 characters, so each random byte maps to a character without modulo bias (256 % 64 == 0).
    public static let allowedCharacters = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_")

    public let raw: String

    public init(raw: String) {
        self.raw = raw
    }

    public var hashed: String {
        SHA256.hash(data: Data(raw.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    public static func generate(
        length: Int = 32,
        randomBytes: (Int) throws -> [UInt8] = AppleNonce.secureRandomBytes(count:)
    ) throws -> AppleNonce {
        let characters = try randomBytes(length).map { allowedCharacters[Int($0) % allowedCharacters.count] }
        return AppleNonce(raw: String(characters))
    }

    public static func secureRandomBytes(count: Int) throws -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: count)
        let status = SecRandomCopyBytes(kSecRandomDefault, count, &bytes)
        guard status == errSecSuccess else {
            throw AppleSignInError.randomGenerationFailed(status)
        }
        return bytes
    }
}
