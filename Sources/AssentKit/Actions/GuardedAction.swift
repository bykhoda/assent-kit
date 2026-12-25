/// Something an assistant may propose and only a person may approve.
///
/// The three types keep the three roles apart: `Arguments` are a guess made by a model, `Plan` is what your
/// app worked out from its own data, and `Receipt` is what came back after the plan was carried out.
public protocol GuardedAction: Sendable {
    associatedtype Arguments: Sendable
    associatedtype Plan: Equatable & Sendable
    associatedtype Receipt: Sendable

    var name: ActionName { get }

    /// Turns untrusted arguments into a plan built from the app's own data, or throws.
    ///
    /// The gate calls this a second time after approval and stops if the two plans differ, so the plan must
    /// not contain values that change on their own, such as the current time.
    func plan(for arguments: Arguments) async throws -> Plan

    /// Describes the plan to the person. Mark text that came from anyone else as ``ReviewField/Trust/unverified``.
    func review(of plan: Plan) -> Review

    /// What the person has to do before the plan is carried out.
    func requirement(for plan: Plan) -> Requirement

    /// Carries out the plan. Only ``AssentGate`` can create the approval this needs.
    func perform(_ approval: consuming Approval<Plan>) async throws -> Receipt
}

extension GuardedAction {
    public func requirement(for plan: Plan) -> Requirement {
        .reviewAndAuthentication
    }
}
