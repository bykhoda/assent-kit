// error: missing argument for parameter #1 in call
import AssentKit

struct Pay: GuardedAction {
    let name: ActionName = "pay"
    func plan(for arguments: Int) -> Int { arguments }
    func review(of plan: Int) -> Review { Review(title: "Pay") }
    func perform(_ approval: consuming Approval<Int>) {}
}

func payDirectly() {
    Pay().perform()
}
