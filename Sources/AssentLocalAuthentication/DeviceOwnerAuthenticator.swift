#if canImport(LocalAuthentication)
import AssentKit
import LocalAuthentication

/// Asks for Face ID, Touch ID, Optic ID or the device passcode.
///
/// Every approval asks again: an earlier unlock is never reused.
/// The app needs `NSFaceIDUsageDescription` in its Info.plist.
public struct DeviceOwnerAuthenticator: Authenticator {
    typealias Evaluation = @Sendable (LAPolicy, String) async throws -> Bool

    private let policy: LAPolicy
    private let evaluate: Evaluation

    /// With `allowsPasscode: false`, a person without working biometrics cannot approve anything.
    public init(allowsPasscode: Bool = true) {
        self.init(allowsPasscode: allowsPasscode) { policy, reason in
            try await LAContext().evaluatePolicy(policy, localizedReason: reason)
        }
    }

    init(allowsPasscode: Bool, evaluate: @escaping Evaluation) {
        policy = allowsPasscode ? .deviceOwnerAuthentication : .deviceOwnerAuthenticationWithBiometrics
        self.evaluate = evaluate
    }

    public func authenticate(reason: DisplayText) async throws {
        guard try await evaluate(policy, reason.value) else {
            throw LAError(.authenticationFailed)
        }
    }
}
#endif
