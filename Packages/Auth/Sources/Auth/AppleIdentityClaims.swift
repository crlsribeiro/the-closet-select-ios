import Foundation

/// Claims read from an Apple identity token on device, to fill the sign-up form.
/// The app does not trust these values: the backend verifies the token signature, audience and nonce.
public struct AppleIdentityClaims: Sendable, Equatable {
    public let appleUserId: String
    public let email: String?
    public let isPrivateEmail: Bool

    public init(identityToken: String) throws {
        let parts = identityToken.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 3,
              let data = Self.decodeBase64URL(String(parts[1])),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let subject = object["sub"] as? String,
              !subject.isEmpty
        else {
            throw AppleSignInError.malformedIdentityToken
        }
        appleUserId = subject
        email = object["email"] as? String
        isPrivateEmail = Self.readFlag(object["is_private_email"])
    }

    static func decodeBase64URL(_ value: String) -> Data? {
        var base64 = value
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let remainder = base64.count % 4
        if remainder > 0 {
            base64 += String(repeating: "=", count: 4 - remainder)
        }
        return Data(base64Encoded: base64)
    }

    /// Apple sends this flag as a string ("true") or a boolean, depending on the token version.
    static func readFlag(_ value: Any?) -> Bool {
        switch value {
        case let flag as Bool:
            flag
        case let text as String:
            text == "true"
        default:
            false
        }
    }
}
