// error: 'Approval<Plan>' initializer is inaccessible due to 'package' protection level
import AssentKit
import Foundation

func forge() {
    _ = Approval(plan: "anything", idempotencyKey: UUID())
}
