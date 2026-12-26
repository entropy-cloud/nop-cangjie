// Generated interface listing（对齐 nop-moonbit 的 pkg.generated.mbti）
package state_machine

// 对齐来源：nop-moonbit examples/prototypes/state_machine/pkg.generated.mbti
//
// public struct Transition { id; event; target; guards }
// public struct StateSpec { id; isFinal; transitions }
// public struct StateTable { initial; states } — get(state): Option<StateSpec>
// public class FsmContext { var debitTotal; var creditTotal; var periodStatus; var approver; var predicateEvals }
// public struct EntitySnapshot { createdBy }
// public type PredicateFn = (FsmContext, EntitySnapshot) -> Bool
// public class PredicateRegistry — register / lookup
// public class PermissionTable — put / get
// public enum FsmError { NoTransition | PermissionDenied | GuardRejected } — describe()
// public func defaultRegistry(): PredicateRegistry
// public func finVoucherTable(): StateTable
// public func finVoucherPerms(): PermissionTable
// public func checkPermission(PermissionTable, String, HashSet<String>): Res<Unit, FsmError>
// public func transition(StateTable, PermissionTable, PredicateRegistry, String, String,
//     FsmContext, EntitySnapshot, HashSet<String>): Res<String, FsmError>
