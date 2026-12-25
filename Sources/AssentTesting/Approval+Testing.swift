#if DEBUG
import AssentKit
import Foundation

extension Approval {
    /// An approval nobody gave, for testing the code that spends one.
    ///
    /// It exists only in debug builds: an app that uses it does not compile for release.
    public static func testing(_ plan: Plan, idempotencyKey: UUID = UUID()) -> Self {
        Self(plan: plan, idempotencyKey: idempotencyKey)
    }
}
#endif
