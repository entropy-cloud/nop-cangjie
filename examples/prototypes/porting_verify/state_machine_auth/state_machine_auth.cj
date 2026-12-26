// porting_verify/state_machine_auth：fin-voucher/sal-approval 状态机 + 权限 + fail-closed
package state_machine_auth

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.HashSet

public enum Res<T, E> {
    | Ok(T)
    | Err(E)
}

public struct Transition {
    let event: String
    let target: String
    let guards: ArrayList<String>
    public init(event: String, target: String, guards: ArrayList<String>) {
        this.event = event
        this.target = target
        this.guards = guards
    }
}

public class StateTable {
    let initial: String
    let states: HashMap<String, ArrayList<Transition>>
    public init(initial: String, states: HashMap<String, ArrayList<Transition>>) {
        this.initial = initial
        this.states = states
    }
    public func get(state: String): Option<ArrayList<Transition>> { states.get(state) }
}

public class FsmContext {
    public var approver: String
    public var createdBy: String
    public var periodStatus: String
    public var balanceOk: Bool
    public var guardEvals: Int64
    public init(approver!: String = "", createdBy!: String = "bob",
                periodStatus!: String = "OPEN", balanceOk!: Bool = true) {
        this.approver = approver
        this.createdBy = createdBy
        this.periodStatus = periodStatus
        this.balanceOk = balanceOk
        this.guardEvals = 0
    }
}

public type GuardFn = (FsmContext) -> Bool

public class GuardRegistry {
    let guards: HashMap<String, GuardFn>
    public init() { guards = HashMap<String, GuardFn>() }
    public func register(name: String, f: GuardFn): Unit { guards.add(name, f) }
    public func lookup(name: String): Option<GuardFn> { guards.get(name) }
}

public class PermissionTable {
    let byEvent: HashMap<String, String>
    public init() { byEvent = HashMap<String, String>() }
    public func put(event: String, perm: String): Unit { byEvent.add(event, perm) }
    public func get(event: String): Option<String> { byEvent.get(event) }
}

public enum FsmError {
    | NoTransition(String)
    | PermissionDenied(String)
    | GuardRejected(String)
    public func describe(): String {
        match (this) {
            case NoTransition(s) => "NoTransition(${s})"
            case PermissionDenied(p) => "PermissionDenied(${p})"
            case GuardRejected(g) => "GuardRejected(${g})"
        }
    }
}

func periodOpen(ctx: FsmContext): Bool {
    ctx.guardEvals = ctx.guardEvals + 1
    ctx.periodStatus != "CLOSED"
}

func sodApproverNotCreator(ctx: FsmContext): Bool {
    ctx.guardEvals = ctx.guardEvals + 1
    ctx.approver != ctx.createdBy
}

func balanceGuard(ctx: FsmContext): Bool {
    ctx.guardEvals = ctx.guardEvals + 1
    ctx.balanceOk
}

public func defaultRegistry(): GuardRegistry {
    let r = GuardRegistry()
    r.register("fin.period_open", periodOpen)
    r.register("sod.approver_not_creator", sodApproverNotCreator)
    r.register("fin.balance_ok", balanceGuard)
    r
}

public func finVoucherTable(): StateTable {
    let states = HashMap<String, ArrayList<Transition>>()
    let draft = ArrayList<Transition>()
    let g = ArrayList<String>()
    g.add("fin.balance_ok")
    g.add("fin.period_open")
    draft.add(Transition("post", "POSTED", g))
    states.add("DRAFT", draft)
    states.add("POSTED", ArrayList<Transition>()) // final 零出边
    StateTable("DRAFT", states)
}

public func salApprovalTable(): StateTable {
    let states = HashMap<String, ArrayList<Transition>>()
    let pending = ArrayList<Transition>()
    let g = ArrayList<String>()
    g.add("sod.approver_not_creator")
    pending.add(Transition("approve", "APPROVED", g))
    states.add("PENDING", pending)
    states.add("APPROVED", ArrayList<Transition>())
    StateTable("PENDING", states)
}

public func finVoucherPerms(): PermissionTable {
    let t = PermissionTable()
    t.put("post", "ErpFinVoucher:post")
    t
}

// fail-closed 纯转移函数：未知状态→无边→权限→guards 声明序短路
public func transition(table: StateTable, perms: PermissionTable, registry: GuardRegistry,
                       state: String, event: String, ctx: FsmContext,
                       userPerms: HashSet<String>): Res<String, FsmError> {
    let edges = match (table.get(state)) {
        case Some(e) => e
        case None => return Err<String, FsmError>(FsmError.NoTransition(state))
    }
    var edge = -1
    for (i in 0..edges.size) {
        if (edges[i].event == event) { edge = i }
    }
    if (edge < 0) {
        return Err<String, FsmError>(FsmError.NoTransition(event))
    }
    let e = edges[edge]
    match (perms.get(event)) {
        case Some(required) =>
            if (!userPerms.contains(required)) {
                return Err<String, FsmError>(FsmError.PermissionDenied(required))
            }
        case None =>
            return Err<String, FsmError>(FsmError.PermissionDenied("unregistered:${event}"))
    }
    for (g in e.guards) {
        let f = match (registry.lookup(g)) {
            case Some(fn) => fn
            case None => return Err<String, FsmError>(FsmError.GuardRejected("unregistered:${g}"))
        }
        if (!f(ctx)) {
            return Err<String, FsmError>(FsmError.GuardRejected(g))
        }
    }
    Ok<String, FsmError>(e.target)
}
