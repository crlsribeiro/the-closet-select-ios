import Foundation

/// Field names shared with the backend (the-closet-select-backend, `amplify/auth/apple/custom-auth.ts`).
/// Pinned by `AppleSignInContractTests`.
public enum AppleSignInContract {
    /// Cognito custom attribute (sent as `custom:apple_user_id`).
    public static let appleUserIdAttribute = "apple_user_id"

    /// Answer to the Cognito custom challenge.
    public static func challengeAnswer(identityToken: String, nonce: AppleNonce) throws -> String {
        let data = try JSONEncoder().encode(["identityToken": identityToken, "rawNonce": nonce.raw])
        guard let json = String(data: data, encoding: .utf8) else {
            throw AppleSignInError.encodingFailed
        }
        return json
    }

    /// Validation data for the first sign-up, checked by the pre sign-up trigger.
    public static func validationData(identityToken: String, nonce: AppleNonce) -> [String: String] {
        ["appleIdentityToken": identityToken, "appleRawNonce": nonce.raw]
    }
}
