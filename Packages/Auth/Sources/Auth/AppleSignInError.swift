public enum AppleSignInError: Error, Equatable, Sendable {
    case malformedIdentityToken
    case encodingFailed
    case randomGenerationFailed(Int32)
}
