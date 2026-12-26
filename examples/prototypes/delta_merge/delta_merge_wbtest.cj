// delta_merge contract 差分测试子集（对齐 nop-moonbit delta_merge/contract.mbt）
package delta_merge

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList
import std.collection.HashMap

@Test
func testCheckWriteGates() {
    let t = voucherBaseTable()
    // 只读字段拒绝
    @Assert(match (checkWrite(t, "status")) {
        case Err(ReadOnlyField("status")) => true
        case _ => false
    })
    // 未知字段拒绝
    @Assert(match (checkWrite(t, "nope")) {
        case Err(UnknownWriteField("nope")) => true
        case _ => false
    })
    // 可更新字段通过
    @Assert(match (checkWrite(t, "amount")) {
        case Ok(_) => true
        case _ => false
    })
}

@Test
func testMergeDeltaAppliesRewrites() {
    let base = voucherBaseTable()
    let layers = ArrayList<DeltaLayer>()
    layers.add(voucherDeltaLayer())
    match (mergeDelta(base, layers)) {
        case Ok(m) =>
            @Assert(m.getAction("post").isSome())
            match (m.getAction("post")) {
                case Some(a) => @Assert(a.targetName() == "bizGenPost")
                case None => @Assert(false)
            }
            match (m.getField("remark")) {
                case Some(f) => @Assert(f.fieldTypeName() == "Str")
                case None => @Assert(false)
            }
        case Err(e) => @Assert(false)
    }
}

@Test
func testThinOverrideExtendsSuperRejectsUnknownField() {
    // extends_super 层新增字段 → UnknownField（fail-loud）
    let fields = HashMap<String, FieldDef>()
    fields.add("brandNew", FieldDef(FStr))
    let layer = DeltaLayer(200, extendsSuper: true, fieldRewrites: fields)
    let layers = ArrayList<DeltaLayer>()
    layers.add(layer)
    @Assert(match (mergeDelta(voucherBaseTable(), layers)) {
        case Err(UnknownField("brandNew")) => true
        case _ => false
    })
    // thin_override（覆盖已有 deleted 字段）合法
    let layers2 = ArrayList<DeltaLayer>()
    layers2.add(thinOverrideLayer())
    @Assert(match (mergeDelta(voucherBaseTable(), layers2)) {
        case Ok(m) =>
            match (m.getField("deleted")) {
                case Some(f) => f.fieldTypeName() == "Bool"
                case None => false
            }
        case Err(_) => false
    })
}

@Test
func testPriorityOrderAndConflicts() {
    // 低 priority 先应用，高 priority 后写覆盖；status 覆写计入冲突
    let base = voucherBaseTable()
    let lowFields = HashMap<String, FieldDef>()
    lowFields.add("status", FieldDef(FStr, updatable: false))
    lowFields.add("amount", FieldDef(FAmount, required: true))
    let low = DeltaLayer(10, fieldRewrites: lowFields)
    let highFields = HashMap<String, FieldDef>()
    highFields.add("amount", FieldDef(FStr))
    let high = DeltaLayer(20, fieldRewrites: highFields)
    let layers = ArrayList<DeltaLayer>()
    layers.add(high) // 乱序传入，验证按 priority 排序
    layers.add(low)
    match (mergeWithReport(base, layers)) {
        case Ok(report) =>
            match (report.table.getField("amount")) {
                case Some(f) => @Assert(f.fieldTypeName() == "Str") // high 覆盖
                case None => @Assert(false)
            }
            @Assert(report.conflicts.size == 1) // status ControlledWrite
            @Assert(report.conflicts[0] == "ControlledWrite:status")
        case Err(e) => @Assert(false)
    }
}

@Test
func testTableFieldEq() {
    let a = voucherBaseTable()
    let b = voucherBaseTable()
    @Assert(tableFieldEq(a, b))
    let fields = HashMap<String, FieldDef>()
    fields.add("extra", FieldDef(FStr))
    let layer = DeltaLayer(1, fieldRewrites: fields)
    let layers = ArrayList<DeltaLayer>()
    layers.add(layer)
    match (mergeDelta(b, layers)) {
        case Ok(m) => @Assert(!tableFieldEq(a, m))
        case Err(_) => @Assert(false)
    }
}

@Test
func testMakeLayerAndBizGenActions() {
    let fields = ArrayList<(String, FieldDef)>()
    fields.add(("x", FieldDef(FInt)))
    let actions = ArrayList<(String, ActionDef)>()
    actions.add(("go", ActionDef("impl")))
    let layer = makeLayer(5, extendsSuper: false, fields: fields, actions: actions)
    @Assert(layer.priorityValue() == 5)
    @Assert(bizGenActions().size == 2)
}
