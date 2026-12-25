#if canImport(AppIntents)
import AppIntents
import AssentKit

/// Relies on the system having authenticated the person before it started the intent.
///
/// The system does that only for intents whose `authenticationPolicy` is `requiresLocalDeviceAuthentication`.
/// For any other policy this authenticator refuses.
public struct IntentAuthenticator<Intent: AppIntent>: Authenticator {
    public init() {}

    public func authenticate(reason: DisplayText) throws {
        guard Intent.authenticationPolicy == .requiresLocalDeviceAuthentication else {
            throw IntentPolicyError()
        }
    }
}

/// The intent does not declare `requiresLocalDeviceAuthentication`.
public struct IntentPolicyError: Error {}
#endif
