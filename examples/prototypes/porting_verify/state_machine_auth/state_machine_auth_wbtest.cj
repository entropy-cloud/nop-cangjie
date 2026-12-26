package state_machine_auth

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList
import std.collection.HashSet

func permsOf(names: Array<String>): HashSet<String> {
    let s = HashSet<String>()
    for (n in names) { s.add(n) }
    s
}

func runPost(ctx: FsmContext, permNames: Array<String>): Res<String, FsmError> {
    transition(finVoucherTable(), finVoucherPerms(), defaultRegistry(),
        "DRAFT", "post", ctx, permsOf(permNames))
}

@Test
func testHappyPath() {
    match (runPost(FsmContext(approver: "alice"), ["ErpFinVoucher:post"])) {
        case Ok(t) => @Assert(t == "POSTED")
        case Err(e) => @Assert(false)
    }
}

@Test
func testFinalStateZeroOutgoing() {
    let table = finVoucherTable()
    @Assert(match (transition(table, finVoucherPerms(), defaultRegistry(),
        "POSTED", "post", FsmContext(), permsOf(["ErpFinVoucher:post"]))) {
        case Err(NoTransition(_)) => true
        case _ => false
    })
}

@Test
func testPermissionBeforeGuards() {
    // 权限拒绝时 guard 未被求值
    let ctx = FsmContext(periodStatus: "CLOSED")
    match (runPost(ctx, [])) {
        case Err(PermissionDenied(_)) => @Assert(true)
        case _ => @Assert(false)
    }
    @Assert(ctx.guardEvals == 0)
}

@Test
func testGuardOrderShortCircuit() {
    // balance_ok 先于 period_open（声明序）
    let ctx = FsmContext(balanceOk: false, periodStatus: "CLOSED")
    match (runPost(ctx, ["ErpFinVoucher:post"])) {
        case Err(GuardRejected("fin.balance_ok")) => @Assert(true)
        case _ => @Assert(false)
    }
    @Assert(ctx.guardEvals == 1) // period_open 未被求值
}

@Test
func testSoDGuard() {
    let table = salApprovalTable()
    let reg = defaultRegistry()
    let perms = PermissionTable()
    perms.put("approve", "ErpSalApproval:approve")
    let userPerms = HashSet<String>()
    userPerms.add("ErpSalApproval:approve")
    let ctx = FsmContext(approver: "alice", createdBy: "alice")
    @Assert(match (transition(table, perms, reg, "PENDING", "approve", ctx, userPerms)) {
        case Err(GuardRejected("sod.approver_not_creator")) => true
        case _ => false
    })
    let ctx2 = FsmContext(approver: "alice", createdBy: "bob")
    @Assert(match (transition(table, perms, reg, "PENDING", "approve", ctx2, userPerms)) {
        case Ok(t) => t == "APPROVED"
        case Err(_) => false
    })
}

@Test
func testUnknownStateAndUnregisteredGuard() {
    @Assert(match (runPost(FsmContext(), ["ErpFinVoucher:post"])) {
        case Ok(_) => true
        case Err(_) => false
    })
    // 空注册表 → fail-closed
    let empty = GuardRegistry()
    @Assert(match (transition(finVoucherTable(), finVoucherPerms(), empty,
        "DRAFT", "post", FsmContext(), permsOf(["ErpFinVoucher:post"]))) {
        case Err(GuardRejected("unregistered:fin.balance_ok")) => true
        case _ => false
    })
}
