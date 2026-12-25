#if canImport(AppIntents)
import AppIntents
import AssentAppIntents
import Testing

@Suite("Intent authenticator")
struct IntentAuthenticatorTests {
    @Test("Accepts only intents the system authenticates")
    func policies() {
        #expect(throws: Never.self) {
            try IntentAuthenticator<GuardedIntent>().authenticate(reason: "Transfer")
        }
        #expect(throws: IntentPolicyError.self) {
            try IntentAuthenticator<UnlockedIntent>().authenticate(reason: "Transfer")
        }
        #expect(throws: IntentPolicyError.self) {
            try IntentAuthenticator<OpenIntentStub>().authenticate(reason: "Transfer")
        }
    }
}

private struct GuardedIntent: AppIntent {
    static let title: LocalizedStringResource = "Guarded"
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresLocalDeviceAuthentication

    func perform() async throws -> some IntentResult {
        .result()
    }
}

private struct UnlockedIntent: AppIntent {
    static let title: LocalizedStringResource = "Unlocked"
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    func perform() async throws -> some IntentResult {
        .result()
    }
}

private struct OpenIntentStub: AppIntent {
    static let title: LocalizedStringResource = "Open"

    func perform() async throws -> some IntentResult {
        .result()
    }
}
#endif
