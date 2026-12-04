# Spike 0001 · Sign in with Apple with Amazon Cognito

- Time box: 2026-12-03 → 2026-12-10 (checkpoint from [ADR 0006](../adr/0006-aws-backend-with-amplify-gen2.md))
- Outcome: an ADR (adopted approach) or a fallback decision

## Questions
1. Can the **native** "Sign in with Apple" button produce Cognito **user pool** tokens (needed for AppSync owner auth)?
2. Can we **revoke** Apple tokens when a user deletes the account (App Store guideline 5.1.1(v))?
3. What is the simplest approach that answers yes to both?

## Research (2026-12-03)
- Cognito documents Sign in with Apple for **identity pools** (AWS credentials) and for user pools through the **hosted UI** (web flow). No documented path takes the native token straight into a user pool. Sources: [Cognito: Apple as identity pool IdP](https://docs.aws.amazon.com/cognito/latest/developerguide/apple.html), [AWS blog: Apple + Amplify Swift](https://aws.amazon.com/blogs/mobile/federating-users-using-sign-in-with-apple-and-aws-amplify-for-swift), [re:Post](https://repost.aws/questions/QUHBQpG483T5uMMlzc0W1Y-g/can-cognito-custom-developer-authenticated-identities-flow-work-with-native-apple-login-tokens-instead-of-web-apple-login-tokens).
- Apple's `/auth/revoke` is the only way to invalidate Sign in with Apple tokens; no AWS documentation says Cognito calls it. Sources: [Apple TN3194](https://developer.apple.com/documentation/technotes/tn3194-handling-account-deletions-and-revoking-tokens-for-sign-in-with-apple.md), [Guideline 5.1.1](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion).

## Options
| | A. Hosted UI (web) | **B. Native button + Cognito custom auth** | C. Identity pool |
|---|---|---|---|
| UX | Web sheet | **Native button** | Native button |
| Effort | Low | Medium | High |
| Token revocation | Hard: the app never sees Apple tokens | **Yes**: backend keeps Apple's refresh token | Yes |
| Fits user pool + AppSync | Yes | **Yes** | No |

**Chosen for the spike: B.** Fallback: A.

## Flow (option B)
```
iPhone                                   Backend (Amplify Gen 2)                     Apple
  │ ASAuthorizationAppleIDButton
  │── nonce (raw), SHA-256 sent to Apple ────────────────────────────────────────────▶ │
  │◀─ identityToken (JWT) + authorizationCode ────────────────────────────────────────│
  │── Cognito signIn (CUSTOM_WITHOUT_SRP) ─▶ DefineAuthChallenge
  │── confirmSignIn(identityToken + raw nonce) ─▶ VerifyAuthChallengeResponse
  │                                           ├─ verifyAppleIdentityToken (sig, iss, aud, exp, nonce)
  │◀─ user pool tokens ─────────────────────  └─ code → refresh token (client secret, .p8) ─▶ │
  │                                              stored encrypted, owner-scoped
  │── deleteAccount ──────────────────────▶ Lambda: revoke Apple refresh token ──────────▶ │
                                              delete data, photos, Cognito user
```

## Work items
| # | Item | Status |
|---|---|---|
| 1 | Verify Apple identity tokens (signature, issuer, audience, expiry, nonce) — unit tested | ✅ backend PR #7 |
| 2 | Build Apple client secret (ES256, kid, team, client id, ≤ 6 months) — unit tested | ✅ backend PR #7 |
| 3 | Apple Developer: enable Sign in with Apple on the Dev App ID; create a Sign in with Apple key (.p8) | ⬜ owner |
| 4 | Secrets: team id, key id, private key via Amplify `secret()` (SSM) | ⬜ |
| 5 | Cognito custom auth triggers (define / create / verify) + pre sign-up | ✅ backend PR #8 |
| 6 | Code → refresh token exchange (storage wiring pending item 4) | ✅ logic, backend PR #9 |
| 7 | iOS: nonce, identity claims, backend contract, Dev-only spike screen | ✅ this PR (Cognito call after item 3) |
| 8 | Delete account: revoke-then-forget logic | ✅ logic, backend PR #9 (API wiring pending) |

## Success criteria
- Native button → user pool tokens on a real iPhone.
- Deleting the account calls Apple `/auth/revoke` successfully and removes the Cognito user.
- All logic covered by unit tests; no secret in code or logs.
