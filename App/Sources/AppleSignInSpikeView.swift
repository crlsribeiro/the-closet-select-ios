import AuthenticationServices
import Auth
import DesignSystem
import SwiftUI

/// Spike 0001 (Dev builds only): proves the native Sign in with Apple button returns
/// an identity token whose claims and nonce match what the backend expects.
/// The Cognito call is added once the Apple key is configured.
struct AppleSignInSpikeView: View {
    @State private var nonce: AppleNonce?
    @State private var status = "Not started"

    var body: some View {
        VStack(spacing: 12) {
            SignInWithAppleButton(.signIn) { request in
                let newNonce = try? AppleNonce.generate()
                nonce = newNonce
                request.requestedScopes = [.email]
                request.nonce = newNonce?.hashed
            } onCompletion: { result in
                status = Self.describe(result, nonce: nonce)
            }
            .signInWithAppleButtonStyle(.white)
            .frame(height: 50)

            Text(verbatim: status)
                .font(.footnote.monospaced())
                .foregroundStyle(AuraColor.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
    }

    private static func describe(_ result: Result<ASAuthorization, any Error>, nonce: AppleNonce?) -> String {
        switch result {
        case let .failure(error):
            return "Failed: \(error.localizedDescription)"
        case let .success(authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let tokenData = credential.identityToken,
                  let token = String(data: tokenData, encoding: .utf8),
                  let nonce,
                  let claims = try? AppleIdentityClaims(identityToken: token),
                  (try? AppleSignInContract.challengeAnswer(identityToken: token, nonce: nonce)) != nil
            else {
                return "Signed in, but the identity token could not be read"
            }
            let hasCode = credential.authorizationCode != nil
            let email = claims.email ?? "hidden"
            return "Apple user \(claims.appleUserId)\nE-mail: \(email)\nAuthorization code: \(hasCode)"
        }
    }
}
