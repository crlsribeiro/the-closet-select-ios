import Testing
@testable import Auth

@Suite("AppleNonce")
struct AppleNonceTests {
    @Test("The hashed nonce is the lowercase SHA-256 hex of the raw nonce")
    func hashedNonceIsSHA256Hex() {
        let nonce = AppleNonce(raw: "abc")

        #expect(nonce.hashed == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    }

    @Test("Given random bytes, then the raw nonce has the requested length and only allowed characters")
    func generatedNonceUsesAllowedCharacters() throws {
        let nonce = try AppleNonce.generate(length: 40) { count in (0..<count).map { UInt8($0 % 256) } }

        #expect(nonce.raw.count == 40)
        #expect(nonce.raw.allSatisfy { AppleNonce.allowedCharacters.contains($0) })
    }

    @Test("The alphabet has 64 characters, so byte-to-character mapping has no modulo bias")
    func alphabetHasNoModuloBias() {
        #expect(AppleNonce.allowedCharacters.count == 64)
        #expect(256 % AppleNonce.allowedCharacters.count == 0)
    }

    @Test("The default nonce has 32 characters and two nonces differ")
    func defaultNoncesAreRandom() throws {
        let first = try AppleNonce.generate()
        let second = try AppleNonce.generate()

        #expect(first.raw.count == 32)
        #expect(first != second)
    }
}
