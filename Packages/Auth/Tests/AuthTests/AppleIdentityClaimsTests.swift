import Foundation
import Testing
@testable import Auth

/// Builds an unsigned JWT-shaped string; the backend verifies signatures, the app only reads claims.
func makeToken(payload: String) -> String {
    let encoded = Data(payload.utf8).base64EncodedString()
        .replacingOccurrences(of: "+", with: "-")
        .replacingOccurrences(of: "/", with: "_")
        .replacingOccurrences(of: "=", with: "")
    return "eyJhbGciOiJSUzI1NiJ9.\(encoded).signature"
}

@Suite("AppleIdentityClaims")
struct AppleIdentityClaimsTests {
    @Test("Given an Apple token, then it reads the Apple user id and e-mail")
    func readsUserIdAndEmail() throws {
        let payload = #"{"sub":"001234.abc.5678","email":"g@privaterelay.appleid.com","is_private_email":"true"}"#
        let token = makeToken(payload: payload)

        let claims = try AppleIdentityClaims(identityToken: token)

        #expect(claims.appleUserId == "001234.abc.5678")
        #expect(claims.email == "g@privaterelay.appleid.com")
        #expect(claims.isPrivateEmail)
    }

    @Test("Given is_private_email as a JSON boolean, then it is read too")
    func readsBooleanPrivateEmail() throws {
        let token = makeToken(payload: #"{"sub":"a1","is_private_email":false}"#)

        let claims = try AppleIdentityClaims(identityToken: token)

        #expect(!claims.isPrivateEmail)
        #expect(claims.email == nil)
    }

    @Test("Given a payload whose base64 needs padding, then it still decodes")
    func decodesUnpaddedBase64URL() throws {
        let claims = try AppleIdentityClaims(identityToken: makeToken(payload: #"{"sub":"ab"}"#))

        #expect(claims.appleUserId == "ab")
    }

    @Test(
        "Given a malformed token, then it throws",
        arguments: [
            "not-a-jwt",
            "a.b",
            "a.%%%.c",
            makeToken(payload: "not json"),
            makeToken(payload: #"{"email":"x"}"#)
        ]
    )
    func rejectsMalformedTokens(token: String) {
        #expect(throws: AppleSignInError.malformedIdentityToken) {
            try AppleIdentityClaims(identityToken: token)
        }
    }
}
