import Foundation
import Testing
@testable import Auth

/// Contract with the backend (the-closet-select-backend, amplify/auth/apple/custom-auth.ts).
/// If a key changes on either side, Sign in with Apple stops working: these tests pin the names.
@Suite("AppleSignInContract")
struct AppleSignInContractTests {
    let nonce = AppleNonce(raw: "raw-nonce")

    @Test("The challenge answer is JSON with identityToken and rawNonce")
    func challengeAnswerKeys() throws {
        let answer = try AppleSignInContract.challengeAnswer(identityToken: "token", nonce: nonce)

        let decoded = try JSONDecoder().decode([String: String].self, from: Data(answer.utf8))
        #expect(decoded == ["identityToken": "token", "rawNonce": "raw-nonce"])
    }

    @Test("Sign-up validation data uses appleIdentityToken and appleRawNonce")
    func validationDataKeys() {
        let data = AppleSignInContract.validationData(identityToken: "token", nonce: nonce)

        #expect(data == ["appleIdentityToken": "token", "appleRawNonce": "raw-nonce"])
    }

    @Test("The linked Apple user id attribute matches custom:apple_user_id")
    func appleUserIdAttribute() {
        #expect(AppleSignInContract.appleUserIdAttribute == "apple_user_id")
    }
}
