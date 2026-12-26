// delta_merge 原型：Delta 分层合并（对齐 nop-moonbit examples/prototypes/delta_merge）。
// 语义面：priority 高者覆盖低者；extends_super 层先回退到父层字段集合再做覆盖；
// merge_with_report 输出冲突清单（同 priority 双写 / 受控字段覆写）；check_write 是
// 写权限闸（只读字段拒绝、未知字段拒绝）。
// Cangjie 移植说明：MoonBit Map → std.collection.HashMap；TreeMap 语义以
// 排序键数组承载（保持确定性合并序）。
package delta_merge

import std.collection.ArrayList
import std.collection.HashMap

// Res：双轨返回（本包本地定义，对应 MoonBit Result[T,E]）
public enum Res<T, E> {
    | Ok(T)
    | Err(E)
}

// ===== 字段/动作定义 =====

public enum FieldType {
    | FStr
    | FAmount
    | FBool
    | FDate
    | FTimestamp
    | FInt
    | FLong
}

public enum FieldDefault {
    | NoDefault
    | DefInt(Int64)
    | DefBool(Bool)
}

public struct FieldDef <: Equatable<FieldDef> {
    let ftype: FieldType
    let required: Bool
    let updatable: Bool
    let defaultValue: FieldDefault

    public init(ftype: FieldType, required!: Bool = false, updatable!: Bool = true,
                defaultValue!: FieldDefault = FieldDefault.NoDefault) {
        this.ftype = ftype
        this.required = required
        this.updatable = updatable
        this.defaultValue = defaultValue
    }

    public operator func ==(that: FieldDef): Bool {
        updatable == that.updatable && required == that.required
    }
    public func fieldTypeName(): String {
        match (ftype) {
            case FStr => "Str"
            case FAmount => "Amount"
            case FBool => "Bool"
            case FDate => "Date"
            case FTimestamp => "Timestamp"
            case FInt => "Int"
            case FLong => "Long"
        }
    }
    public func isUpdatable(): Bool { updatable }
}

public struct ActionDef <: Equatable<ActionDef> {
    let target: String
    public init(target: String) { this.target = target }
    public operator func ==(that: ActionDef): Bool { target == that.target }
    public func targetName(): String { target }
}

// ===== 模型表与 Delta 层 =====

public class ModelTable {
    let entity: String
    let fields: HashMap<String, FieldDef>
    let actions: HashMap<String, ActionDef>
    public init(entity: String, fields!: HashMap<String, FieldDef> = HashMap<String, FieldDef>(),
                actions!: HashMap<String, ActionDef> = HashMap<String, ActionDef>()) {
        this.entity = entity
        this.fields = fields
        this.actions = actions
    }
    public func entityName(): String { entity }
    public func fieldNames(): ArrayList<String> { sortedKeys(fields) }
    public func actionNames(): ArrayList<String> { sortedActionKeys(actions) }
    public func getField(name: String): Option<FieldDef> { fields.get(name) }
    public func getAction(name: String): Option<ActionDef> { actions.get(name) }
    public func putField(name: String, def: FieldDef): Unit { fields.add(name, def) }
    public func putAction(name: String, def: ActionDef): Unit { actions.add(name, def) }
}

public class DeltaLayer {
    let priority: Int64
    let extendsSuper: Bool
    let fieldRewrites: HashMap<String, FieldDef>
    let actionRewrites: HashMap<String, ActionDef>
    public init(priority: Int64, extendsSuper!: Bool = false,
                fieldRewrites!: HashMap<String, FieldDef> = HashMap<String, FieldDef>(),
                actionRewrites!: HashMap<String, ActionDef> = HashMap<String, ActionDef>()) {
        this.priority = priority
        this.extendsSuper = extendsSuper
        this.fieldRewrites = fieldRewrites
        this.actionRewrites = actionRewrites
    }
    public func priorityValue(): Int64 { priority }
}

public enum WriteError {
    | ReadOnlyField(String)
    | UnknownWriteField(String)

    public func describe(): String {
        match (this) {
            case ReadOnlyField(f) => "ReadOnlyField(${f})"
            case UnknownWriteField(f) => "UnknownWriteField(${f})"
        }
    }
}

public enum MergeError {
    | UnknownField(String)
    | UnknownAction(String)
    | ControlledWrite(String)

    public func describe(): String {
        match (this) {
            case UnknownField(f) => "UnknownField(${f})"
            case UnknownAction(a) => "UnknownAction(${a})"
            case ControlledWrite(f) => "ControlledWrite(${f})"
        }
    }
}

public struct MergeReport {
    let table: ModelTable
    let conflicts: ArrayList<String>
    public init(table: ModelTable, conflicts: ArrayList<String>) {
        this.table = table
        this.conflicts = conflicts
    }
}

func sortedKeys(m: HashMap<String, FieldDef>): ArrayList<String> {
    let ks = ArrayList<String>()
    for (k in m.keys()) { ks.add(k) }
    insertionSort(ks)
    ks
}

func sortedActionKeys(m: HashMap<String, ActionDef>): ArrayList<String> {
    let ks = ArrayList<String>()
    for (k in m.keys()) { ks.add(k) }
    insertionSort(ks)
    ks
}

func insertionSort(xs: ArrayList<String>): Unit {
    for (i in 1..xs.size) {
        let key = xs[i]
        var j = i - 1
        while (j >= 0 && xs[j] > key) {
            xs[j + 1] = xs[j]
            j = j - 1
        }
        xs[j + 1] = key
    }
}

// ===== 语料构造（voucher_base_table / voucher_delta_layer / thin_override_layer） =====

public func voucherBaseTable(): ModelTable {
    let t = ModelTable("io.nop.biz.Voucher")
    t.putField("voucherNo", FieldDef(FStr, required: true, updatable: false))
    t.putField("amount", FieldDef(FAmount, required: true))
    t.putField("status", FieldDef(FStr, updatable: false))
    t.putField("deleted", FieldDef(FBool, defaultValue: DefBool(false)))
    t.putAction("submit", ActionDef("submitVoucher"))
    t.putAction("post", ActionDef("postVoucher"))
    t
}

public func voucherDeltaLayer(): DeltaLayer {
    let fields = HashMap<String, FieldDef>()
    fields.add("remark", FieldDef(FStr))
    fields.add("amount", FieldDef(FAmount, required: true))
    let actions = HashMap<String, ActionDef>()
    actions.add("post", ActionDef("bizGenPost"))
    DeltaLayer(100, extendsSuper: false, fieldRewrites: fields, actionRewrites: actions)
}

public func thinOverrideLayer(): DeltaLayer {
    let fields = HashMap<String, FieldDef>()
    fields.add("deleted", FieldDef(FBool, defaultValue: DefBool(false)))
    DeltaLayer(200, extendsSuper: true, fieldRewrites: fields, actionRewrites: HashMap<String, ActionDef>())
}

public func bizGenActions(): ArrayList<String> {
    let xs = ArrayList<String>()
    xs.add("post")
    xs.add("submit")
    xs
}

public func makeLayer(priority: Int64, extendsSuper!: Bool,
                      fields!: ArrayList<(String, FieldDef)>,
                      actions!: ArrayList<(String, ActionDef)>): DeltaLayer {
    let fr = HashMap<String, FieldDef>()
    for ((k, v) in fields) { fr.add(k, v) }
    let ar = HashMap<String, ActionDef>()
    for ((k, v) in actions) { ar.add(k, v) }
    DeltaLayer(priority, extendsSuper: extendsSuper, fieldRewrites: fr, actionRewrites: ar)
}

// ===== 写权限闸 =====

public func checkWrite(table: ModelTable, propName: String): Res<Unit, WriteError> {
    match (table.getField(propName)) {
        case Some(f) =>
            if (f.isUpdatable()) {
                Ok<Unit, WriteError>(())
            } else {
                Err<Unit, WriteError>(WriteError.ReadOnlyField(propName))
            }
        case None => Err<Unit, WriteError>(WriteError.UnknownWriteField(propName))
    }
}

// ===== 合并引擎 =====

// 合并单层：delta 字段覆盖 base；extends_super 只允许覆盖已存在字段（新增字段报 UnknownField），
// 非 extends_super 层允许新增字段；受控字段（status）被覆盖时报告 ControlledWrite。
func mergeOneLayer(base: ModelTable, layer: DeltaLayer, conflicts: ArrayList<String>): Res<Unit, MergeError> {
    let fks = sortedKeys(layer.fieldRewrites)
    for (k in fks) {
        match (layer.fieldRewrites.get(k)) {
            case Some(def) =>
                match (base.getField(k)) {
                    case Some(old) =>
                        if (k == "status") {
                            conflicts.add("ControlledWrite:${k}")
                        }
                        if (!def.isUpdatable() && old.isUpdatable() && layer.extendsSuper) {
                            conflicts.add("ShrinkUpdatable:${k}")
                        }
                        base.putField(k, def)
                    case None =>
                        if (layer.extendsSuper) {
                            return Err<Unit, MergeError>(MergeError.UnknownField(k))
                        }
                        base.putField(k, def)
                }
            case None => ()
        }
    }
    let aks = sortedActionKeys(layer.actionRewrites)
    for (k in aks) {
        match (layer.actionRewrites.get(k)) {
            case Some(def) => base.putAction(k, def)
            case None => ()
        }
    }
    Ok<Unit, MergeError>(())
}

public func mergeDelta(table: ModelTable, layers: ArrayList<DeltaLayer>): Res<ModelTable, MergeError> {
    match (mergeWithReport(table, layers)) {
        case Ok(report) => Ok<ModelTable, MergeError>(report.table)
        case Err(e) => Err<ModelTable, MergeError>(e)
    }
}

// 按 priority 升序逐层合并（priority 小者优先应用，高 priority 后写覆盖）；
// 返回带冲突清单的报告。
public func mergeWithReport(table: ModelTable, layers: ArrayList<DeltaLayer>): Res<MergeReport, MergeError> {
    // 复制层列表并按 priority 升序稳定排序（插入排序）
    let ordered = ArrayList<DeltaLayer>()
    for (l in layers) { ordered.add(l) }
    for (i in 1..ordered.size) {
        let key = ordered[i]
        var j = i - 1
        while (j >= 0 && ordered[j].priorityValue() > key.priorityValue()) {
            ordered[j + 1] = ordered[j]
            j = j - 1
        }
        ordered[j + 1] = key
    }
    let merged = ModelTable(table.entityName(),
        fields: HashMap<String, FieldDef>(), actions: HashMap<String, ActionDef>())
    // 深拷贝 base
    for (k in table.fieldNames()) {
        match (table.getField(k)) {
            case Some(def) => merged.putField(k, def)
            case None => ()
        }
    }
    for (k in table.actionNames()) {
        match (table.getAction(k)) {
            case Some(def) => merged.putAction(k, def)
            case None => ()
        }
    }
    let conflicts = ArrayList<String>()
    for (layer in ordered) {
        match (mergeOneLayer(merged, layer, conflicts)) {
            case Ok(_) => ()
            case Err(e) => return Err<MergeReport, MergeError>(e)
        }
    }
    Ok<MergeReport, MergeError>(MergeReport(merged, conflicts))
}

// 表字段等值（仅比较字段集合与 updatable 语义面）
public func tableFieldEq(a: ModelTable, b: ModelTable): Bool {
    let ak = a.fieldNames()
    let bk = b.fieldNames()
    if (ak.size != bk.size) { return false }
    for (i in 0..ak.size) {
        if (ak[i] != bk[i]) { return false }
        match ((a.getField(ak[i]), b.getField(bk[i]))) {
            case (Some(x), Some(y)) =>
                if (x.isUpdatable() != y.isUpdatable()) { return false }
            case _ => return false
        }
    }
    true
}
