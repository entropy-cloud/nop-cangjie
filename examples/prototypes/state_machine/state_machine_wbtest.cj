// WI30 contract 差分测试子集（对齐 nop-moonbit state_machine/contract.mbt）
package state_machine

import value_and_errors.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList
import std.collection.HashMap
import std.collection.HashSet

func permsOf(names: Array<String>): HashSet<String> {
    let s = HashSet<String>()
    for (n in names) { s.add(n) }
    s
}

func balancedCtx(approver!: String = "alice", period!: String = "OPEN"): FsmContext {
    let ctx = FsmContext()
    ctx.debitTotal = Some(decParse("100.00").getOrThrow())
    ctx.creditTotal = Some(decParse("100.00").getOrThrow())
    ctx.periodStatus = period
    ctx.approver = approver
    ctx
}

func unbalancedCtx(): FsmContext {
    let ctx = FsmContext()
    ctx.debitTotal = Some(decParse("100.00").getOrThrow())
    ctx.creditTotal = Some(decParse("90.00").getOrThrow())
    ctx
}

func doTransition(state: String, event: String, ctx: FsmContext, perms: HashSet<String>): Res<String, FsmError> {
    transition(finVoucherTable(), finVoucherPerms(), defaultRegistry(),
        state, event, ctx, EntitySnapshot("bob"), perms)
}

@Test
func testHappyPath() {
    let r = doTransition("DRAFT", "post", balancedCtx(), permsOf(["ErpFinVoucher:post"]))
    match (r) {
        case Ok(t) => @Assert(t == "POSTED")
        case Err(e) => @Assert(false)
    }
}

@Test
func testFinalStateZeroOutgoing() {
    // ⑤ POSTED final 零出边：任何事件 → NoTransition（fail-loud）
    @Assert(match (doTransition("POSTED", "post", balancedCtx(), permsOf(["ErpFinVoucher:post"]))) {
        case Err(NoTransition(_, _)) => true
        case _ => false
    })
    // 未知事件归同一通道
    @Assert(match (doTransition("DRAFT", "reverse", balancedCtx(), permsOf(["ErpFinVoucher:post"]))) {
        case Err(NoTransition(_, _)) => true
        case _ => false
    })
}

@Test
func testPermissionBeforeWhen() {
    // A-4 顺序断言：权限拒绝时 balance 谓词必须未被求值
    let ctx = unbalancedCtx()
    let r = doTransition("DRAFT", "post", ctx, permsOf([]))
    @Assert(match (r) {
        case Err(PermissionDenied(_, _)) => true
        case _ => false
    })
    @Assert(ctx.predicateEvals == 0)
}

@Test
func testUnregisteredEventFailClosed() {
    // ⑤ 无边即拒绝：语料 reverse 权限存在于 action 层但 fsm 无反审边 → NoTransition
    @Assert(match (doTransition("DRAFT", "reverse", balancedCtx(), permsOf(["ErpFinVoucher:reverse"]))) {
        case Err(NoTransition(_, _)) => true
        case _ => false
    })
    // 表缺事件行 → PermissionDenied("unregistered:<event>")（直接测权限检查点）
    let emptyPerms = PermissionTable()
    @Assert(match (checkPermission(emptyPerms, "post", permsOf(["ErpFinVoucher:post"]))) {
        case Err(PermissionDenied(_, "unregistered:post")) => true
        case _ => false
    })
}

@Test
func testGuardRejectedUnbalanced() {
    // balance_ok 拒绝（unbalanced）
    let r = doTransition("DRAFT", "post", unbalancedCtx(), permsOf(["ErpFinVoucher:post"]))
    @Assert(match (r) {
        case Err(GuardRejected("fin.balance_ok")) => true
        case _ => false
    })
}

@Test
func testGuardRejectedClosedPeriod() {
    // period_open 拒绝（期间 CLOSED）
    let r = doTransition("DRAFT", "post", balancedCtx(period: "CLOSED"), permsOf(["ErpFinVoucher:post"]))
    @Assert(match (r) {
        case Err(GuardRejected("fin.period_open")) => true
        case _ => false
    })
    // 双 CLOSED 值折叠：CLOSED_FINAL 同样拒绝
    @Assert(match (doTransition("DRAFT", "post", balancedCtx(period: "CLOSED_FINAL"), permsOf(["ErpFinVoucher:post"]))) {
        case Err(GuardRejected("fin.period_open")) => true
        case _ => false
    })
}

@Test
func testUnregisteredPredicateFailClosed() {
    // 未注册谓词 → GuardRejected("unregistered:<name>")，与求值 false 同型错误通道
    let table = finVoucherTable()
    let perms = finVoucherPerms()
    let reg = PredicateRegistry() // 空注册表（fail-closed 裁剪副本）
    let r = transition(table, perms, reg, "DRAFT", "post", balancedCtx(),
        EntitySnapshot("bob"), permsOf(["ErpFinVoucher:post"]))
    @Assert(match (r) {
        case Err(GuardRejected("unregistered:fin.balance_ok")) => true
        case _ => false
    })
}

@Test
func testDecOrZeroNormalization() {
    // null → ZERO 归一：debit/credit 均空时 balance_ok 通过
    let ctx = FsmContext() // 无金额
    let r = doTransition("DRAFT", "post", ctx, permsOf(["ErpFinVoucher:post"]))
    match (r) {
        case Ok(t) => @Assert(t == "POSTED")
        case Err(e) => @Assert(false)
    }
}

@Test
func testSoDRegistry() {
    // sod.approver_not_creator 谓词注册表投影（sal_approval）
    let reg = defaultRegistry()
    match (reg.lookup("sod.approver_not_creator")) {
        case Some(p) =>
            let ctx = FsmContext()
            ctx.approver = "alice"
            @Assert(p(ctx, EntitySnapshot("alice")) == false)
            @Assert(p(ctx, EntitySnapshot("bob")) == true)
        case None => @Assert(false)
    }
}
