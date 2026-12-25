#if canImport(LocalAuthentication)
@testable import AssentLocalAuthentication
import LocalAuthentication
import Testing

@Suite("Device owner authenticator")
struct DeviceOwnerAuthenticatorTests {
    @Test("Passes the reason and the policy to the system", arguments: [
        (true, LAPolicy.deviceOwnerAuthentication),
        (false, .deviceOwnerAuthenticationWithBiometrics),
    ])
    func policy(allowsPasscode: Bool, policy: LAPolicy) async throws {
        try await confirmation { confirm in
            let authenticator = DeviceOwnerAuthenticator(allowsPasscode: allowsPasscode) { usedPolicy, reason in
                #expect(usedPolicy == policy)
                #expect(reason == "Transfer")
                confirm()
                return true
            }
            try await authenticator.authenticate(reason: "Transfer")
        }
    }

    @Test("Treats an answer without an error as a refusal too")
    func refused() async {
        let authenticator = DeviceOwnerAuthenticator(allowsPasscode: true) { _, _ in false }

        await #expect(throws: LAError.self) {
            try await authenticator.authenticate(reason: "Transfer")
        }
    }

    @Test("Passes on the error of the system")
    func failed() async {
        let authenticator = DeviceOwnerAuthenticator(allowsPasscode: true) { _, _ in throw LAError(.userCancel) }

        await #expect(throws: LAError(.userCancel)) {
            try await authenticator.authenticate(reason: "Transfer")
        }
    }
}
#endif
