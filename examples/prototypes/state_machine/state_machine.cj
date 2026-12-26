// WI30 原型：业务状态机 + 凭证平衡（fin-voucher 端到端）。
// 对齐 nop-moonbit examples/prototypes/state_machine（state_table.mbt + contract.mbt）。
// Cangjie 移植说明：MoonBit `mut` 字段 → Cangjie `var` 成员（class）；
// `Result[Unit, FsmError]` → 自定义 `Res` enum（复用 value_and_errors.Res）；
// MoonBit Set → std.collection.HashSet；谓词注册表以函数类型承载（Cangjie 一等函数）。
package state_machine

import value_and_errors.*
import std.collection.ArrayList
import std.collection.HashMap
import std.collection.HashSet

// ===== 转移边与状态表：模型即数据（INV-S6） =====

public struct Transition <: Equatable<Transition> {
    let id: String
    let event: String
    let target: String
    let guards: ArrayList<String>

    public init(id: String, event: String, target: String, guards: ArrayList<String>) {
        this.id = id
        this.event = event
        this.target = target
        this.guards = guards
    }

    public operator func ==(that: Transition): Bool {
        id == that.id && event == that.event && target == that.target
    }
    public func eventId(): String { event }
    public func targetId(): String { target }
    public func guardNames(): ArrayList<String> { guards }
}

public struct StateSpec <: Equatable<StateSpec> {
    let id: String
    let isFinal: Bool
    let transitions: ArrayList<Transition>

    public init(id: String, isFinal!: Bool, transitions!: ArrayList<Transition>) {
        this.id = id
        this.isFinal = isFinal
        this.transitions = transitions
    }

    public operator func ==(that: StateSpec): Bool { id == that.id && isFinal == that.isFinal }
}

public struct StateTable {
    let initial: String
    let states: HashMap<String, StateSpec>
    public init(initial: String, states: HashMap<String, StateSpec>) {
        this.initial = initial
        this.states = states
    }
    public func initialState(): String { initial }
    public func get(state: String): Option<StateSpec> { states.get(state) }
}

// fsm var 投影：ctx（PostingContext）+ entity（快照面）。
// predicate_evals 为 A-4 顺序断言计数器（权限拒绝时 balance 谓词必须未被求值）。
public class FsmContext {
    public var debitTotal: Option<Dec>
    public var creditTotal: Option<Dec>
    public var periodStatus: String
    public var approver: String
    public var predicateEvals: Int64

    public init(debitTotal!: Option<Dec> = None<Dec>, creditTotal!: Option<Dec> = None<Dec>,
                periodStatus!: String = "OPEN", approver!: String = "", predicateEvals!: Int64 = 0) {
        this.debitTotal = debitTotal
        this.creditTotal = creditTotal
        this.periodStatus = periodStatus
        this.approver = approver
        this.predicateEvals = predicateEvals
    }
}

public struct EntitySnapshot <: Equatable<EntitySnapshot> {
    let createdBy: String
    public init(createdBy: String) { this.createdBy = createdBy }
    public operator func ==(that: EntitySnapshot): Bool { createdBy == that.createdBy }
}

// 异构谓词注入载体：函数类型（WI20 §5 实测面）
public type PredicateFn = (FsmContext, EntitySnapshot) -> Bool

// 谓词注册表：状态表 guards 只存谓词名，实现在此注册（INV-S5 解耦）
public class PredicateRegistry {
    let preds: HashMap<String, PredicateFn>
    public init() { preds = HashMap<String, PredicateFn>() }
    public func register(name: String, fn: PredicateFn): Unit { preds.add(name, fn) }
    public func lookup(name: String): Option<PredicateFn> { preds.get(name) }
}

// 权限表：xbiz `<auth permissions="Obj:action"/>` 逐事件投影
public class PermissionTable {
    let byEvent: HashMap<String, String>
    public init() { byEvent = HashMap<String, String>() }
    public func put(event: String, permission: String): Unit { byEvent.add(event, permission) }
    public func get(event: String): Option<String> { byEvent.get(event) }
}

// 转移错误（Result 作为普通数据出口——WI29 工具链事实）
public enum FsmError {
    | NoTransition(String, String)
    | PermissionDenied(String, String)
    | GuardRejected(String)

    public func describe(): String {
        match (this) {
            case NoTransition(state, event) => "NoTransition(${state},${event})"
            case PermissionDenied(event, perm) => "PermissionDenied(${event},${perm})"
            case GuardRejected(name) => "GuardRejected(${name})"
        }
    }
}

// null → ZERO 归一（= WI19 dec_or_zero / Java 侧 nz() 的 Option 投影）
func decOrZero(d: Option<Dec>): Dec {
    match (d) {
        case Some(v) => v
        case None => Dec(0, 0)
    }
}

// fin.balance_ok：validate_balance 的 Dec 定点布尔投影（Σdebit.compareTo(Σcredit) == 0）
func balanceOk(ctx: FsmContext, _entity: EntitySnapshot): Bool {
    ctx.predicateEvals = ctx.predicateEvals + 1
    decCompare(decOrZero(ctx.debitTotal), decOrZero(ctx.creditTotal)) == 0
}

// fin.period_open：fsm when 的期间半边
func periodOpen(ctx: FsmContext, _entity: EntitySnapshot): Bool {
    ctx.periodStatus != "CLOSED" && ctx.periodStatus != "CLOSED_FINAL"
}

// sod.approver_not_creator：sal-approval.fsm.xml:17 SoD when（INV-S4 规范化谓词）
func sodApproverNotCreator(ctx: FsmContext, entity: EntitySnapshot): Bool {
    ctx.approver != entity.createdBy
}

// 生产注册表：三个命名谓词全量注册（fail-closed 测试用裁剪副本另行构造）
public func defaultRegistry(): PredicateRegistry {
    let reg = PredicateRegistry()
    reg.register("fin.balance_ok", balanceOk)
    reg.register("fin.period_open", periodOpen)
    reg.register("sod.approver_not_creator", sodApproverNotCreator)
    reg
}

// fin-voucher.fsm.xml 投影：initial=DRAFT；唯一边 post_POSTED（guards 两谓词）；
// POSTED final="true" 零出边（语料无反审边：冲销=新反向凭证不改原单）。
public func finVoucherTable(): StateTable {
    let states = HashMap<String, StateSpec>()
    let draftEdges = ArrayList<Transition>()
    draftEdgePost(draftEdges)
    states.add("DRAFT", StateSpec("DRAFT", isFinal: false, transitions: draftEdges))
    states.add("POSTED", StateSpec("POSTED", isFinal: true, transitions: ArrayList<Transition>()))
    StateTable("DRAFT", states)
}

func draftEdgePost(edges: ArrayList<Transition>): Unit {
    let guards = ArrayList<String>()
    guards.add("fin.balance_ok")
    guards.add("fin.period_open")
    edges.add(Transition("post_POSTED", "post", "POSTED", guards))
}

// fin-voucher 权限表投影：ErpFinVoucher:post（action-auth.xml 第 25 行 FNPT 挂接）
public func finVoucherPerms(): PermissionTable {
    let t = PermissionTable()
    t.put("post", "ErpFinVoucher:post")
    t
}

// 显式权限检查点（WI13 INV-4 替代注解拦截）：先权限后 when（A-4 语义）。
// fail-closed 双层：表缺事件 → PermissionDenied("unregistered:<event>")。
public func checkPermission(table: PermissionTable, event: String,
                            userPermissions: HashSet<String>): Res<Unit, FsmError> {
    match (table.get(event)) {
        case Some(required) =>
            if (userPermissions.contains(required)) {
                Ok<Unit, FsmError>(())
            } else {
                Err<Unit, FsmError>(FsmError.PermissionDenied(event, required))
            }
        case None =>
            Err<Unit, FsmError>(FsmError.PermissionDenied(event, "unregistered:${event}"))
    }
}

// 纯转移函数，固定序（WI20 §4）：未知状态 → 无边（含终态零出边）→ 权限检查点 →
// when 合取（声明序短路；未注册谓词 fail-closed → GuardRejected("unregistered:<name>")）。
public func transition(table: StateTable, perms: PermissionTable, registry: PredicateRegistry,
                       state: String, event: String, ctx: FsmContext, entity: EntitySnapshot,
                       userPermissions: HashSet<String>): Res<String, FsmError> {
    // ① 未知状态（含词表外值）→ 无边
    let spec = match (table.get(state)) {
        case Some(s) => s
        case None => return Err<String, FsmError>(FsmError.NoTransition(state, event))
    }
    // ② 事件无边（终态零出边 / 未知事件均归此通道，fail-loud 显式 NoTransition）
    var edge: Option<Transition> = None<Transition>
    for (t in spec.transitions) {
        if (t.eventId() == event) {
            edge = Some(t)
        }
    }
    let e = match (edge) {
        case Some(t) => t
        case None => return Err<String, FsmError>(FsmError.NoTransition(state, event))
    }
    // ③ 权限检查点：先于 when（无权限者不得探测业务条件）
    match (checkPermission(perms, event, userPermissions)) {
        case Ok(_) => ()
        case Err(err) => return Err<String, FsmError>(err)
    }
    // ④ when 合取：声明序短路，fail-closed
    for (g in e.guardNames()) {
        let pred = match (registry.lookup(g)) {
            case Some(p) => p
            case None => return Err<String, FsmError>(FsmError.GuardRejected("unregistered:${g}"))
        }
        if (!pred(ctx, entity)) {
            return Err<String, FsmError>(FsmError.GuardRejected(g))
        }
    }
    Ok<String, FsmError>(e.targetId())
}
