// WI28 原型：AST → enum VM（对齐 nop-moonbit examples/prototypes/enum_vm）。
// 节点集/值域/错误族承袭 WI16 scratch；树遍历求值器（参照实现 W-2）与
// 指令编译 + VM 解释循环（W-3/W-4）共享语义辅助，保证错误分类与值语义一致。
// Cangjie 移植说明：MoonBit raise → Cangjie throw（EvalException 携带 EvalError 枚举）；
// Array[(String, Value)] 记录 → ArrayList<(String, Value)> 元组。
package enum_vm

import std.collection.ArrayList
import std.convert.*
import std.math.*
import std.collection.HashMap

// ===== enum AST：Expr 变体集（FormulaAstNode 投影子集） =====

public enum Expr {
    | ENum(Float64)
    | EStr(String)
    | EBool(Bool)
    | ENull
    | EUndefLit
    | EVar(String)
    | EUn(String, Expr)
    | EBin(String, Expr, Expr)
    | ELog(String, Expr, Expr)
    | ECoalesce(Expr, Expr)
    | ETernary(Expr, Expr, Expr)
    | EMember(Expr, String, Bool)
    | ECall(String, ArrayList<Expr>)
}

// ===== 值域：JS 语义（VNull/VUndef/VBool/VNum/VStr/VList/VObj） =====

public enum Value {
    | VNull
    | VUndef
    | VBool(Bool)
    | VNum(Float64)
    | VStr(String)
    | VList(ArrayList<Value>)
    | VObj(ArrayList<(String, Value)>)
}

// ===== 求值错误族（与树遍历形态完全对齐；定位字段保留 = prop 名） =====

public enum EvalError {
    | EUndefinedVar(String)
    | EUnpopulatedAccess(String)
    | EBadCallTarget(String)
    | EBadOperand(String)

    public func describe(): String {
        match (this) {
            case EUndefinedVar(v) => "EUndefinedVar(${v})"
            case EUnpopulatedAccess(p) => "EUnpopulatedAccess(${p})"
            case EBadCallTarget(f) => "EBadCallTarget(${f})"
            case EBadOperand(d) => "EBadOperand(${d})"
        }
    }
}

// Cangjie 无 checked 异常族，用携带 EvalError 的异常类承载 raise 语义
public class EvalException <: Exception {
    let err: EvalError
    public init(err: EvalError) {
        super(err.describe())
        this.err = err
    }
    public func error(): EvalError { err }
}

// 错误等值（run_pair 双轨对照用）
public func errEq(a: EvalError, b: EvalError): Bool {
    match ((a, b)) {
        case (EUndefinedVar(x), EUndefinedVar(y)) => x == y
        case (EUnpopulatedAccess(x), EUnpopulatedAccess(y)) => x == y
        case (EBadCallTarget(x), EBadCallTarget(y)) => x == y
        case (EBadOperand(x), EBadOperand(y)) => x == y
        case _ => false
    }
}

// ===== 求值环境 =====

public class Env {
    let vars: HashMap<String, Value>
    public init() { vars = HashMap<String, Value>() }
    public static func fromArray(entries: ArrayList<(String, Value)>): Env {
        let e = Env()
        for ((k, v) in entries) { e.vars.add(k, v) }
        e
    }
    public func put(k: String, v: Value): Unit { vars.add(k, v) }
    public func get(k: String): Option<Value> { vars.get(k) }
}

// ===== 共享语义辅助 =====

func truthy(v: Value): Bool {
    match (v) {
        case VNull => false
        case VUndef => false
        case VBool(b) => b
        case VNum(n) => n != 0.0
        case VStr(s) => s != ""
        case _ => true
    }
}

func toNum(v: Value): Float64 {
    match (v) {
        case VNum(n) => n
        case VBool(b) => if (b) { 1.0 } else { 0.0 }
        case VNull => 0.0
        case VUndef => Float64.NaN
        case VStr(s) =>
            match (Float64.tryParse(s)) {
                case Some(n) => n
                case None => Float64.NaN
            }
        case _ => Float64.NaN
    }
}

func toDisp(v: Value): String {
    match (v) {
        case VNull => "null"
        case VUndef => "undefined"
        case VBool(b) => if (b) { "true" } else { "false" }
        case VNum(n) =>
            if (n == floor(n) && !n.isNaN()) { "${Int64(n)}" } else { "${n}" }
        case VStr(s) => s
        case _ => "[object]"
    }
}

// == 语义：null/undefined 互等，跨类型 false
func valueEq(a: Value, b: Value): Bool {
    match ((a, b)) {
        case (VNull, VNull) => true
        case (VNull, VUndef) => true
        case (VUndef, VNull) => true
        case (VUndef, VUndef) => true
        case (VBool(x), VBool(y)) => x == y
        case (VNum(x), VNum(y)) => x == y
        case (VStr(x), VStr(y)) => x == y
        case _ => false
    }
}

// 比较语义：string-string 字典序，否则数值
func compareValues(l: Value, r: Value): Option<Int64> {
    match ((l, r)) {
        case (VStr(x), VStr(y)) =>
            Some(if (x < y) { -1 } else if (x > y) { 1 } else { 0 })
        case _ =>
            let ln = toNum(l)
            let rn = toNum(r)
            if (ln.isNaN() || rn.isNaN()) { None<Int64> }
            else { Some(if (ln < rn) { -1 } else if (ln > rn) { 1 } else { 0 }) }
    }
}

func arith(l: Value, r: Value, isDiv!: Bool = false, isMod!: Bool = false): Value {
    let ln = toNum(l)
    let rn = toNum(r)
    if (isDiv) {
        return VNum(ln / rn) // JS 语义：除零 = Infinity 值，非错误
    }
    if (isMod) {
        return VNum(fmod(ln, rn))
    }
    VNum(ln + rn)
}

func memberGet(base: Value, propName: String, optional!: Bool = false): Value {
    match (base) {
        case VNull =>
            if (optional) { VUndef } else { throw EvalException(EUnpopulatedAccess(propName)) }
        case VObj(entries) =>
            for ((k, v) in entries) {
                if (k == propName) { return v }
            }
            VUndef
        case _ => VUndef
    }
}

// 内置函数表运行期分派（IF 已在编译期展开为跳转组）
func callBuiltin(name: String, args: ArrayList<Value>): Value {
    if (name == "SUM") {
        var acc: Float64 = 0.0
        for (v in args) {
            match (v) {
                case VList(items) =>
                    for (it in items) { acc = acc + toNum(it) }
                case _ => acc = acc + toNum(v)
            }
        }
        return VNum(acc)
    }
    if (name == "LEN") {
        if (args.size < 1) {
            throw EvalException(EBadCallTarget("LEN requires 1 argument"))
        }
        return VNum(Float64(toDisp(args[0]).size))
    }
    throw EvalException(EBadCallTarget(name))
}

// ===== 树遍历求值器（参照实现，W-2 对照物） =====

public func eval(e: Expr, env: Env): Value {
    match (e) {
        case ENum(n) => VNum(n)
        case EStr(s) => VStr(s)
        case EBool(b) => VBool(b)
        case ENull => VNull
        case EUndefLit => VUndef
        case EVar(name) =>
            match (env.get(name)) {
                case Some(v) => v
                case None => throw EvalException(EUndefinedVar(name))
            }
        case EUn(op, x) =>
            let v = eval(x, env)
            if (op == "!") { VBool(!truthy(v)) }
            else if (op == "-") { VNum(-toNum(v)) }
            else { VNum(toNum(v)) } // "+"
        case EBin(op, l, r) =>
            let lv = eval(l, env)
            let rv = eval(r, env)
            match (op) {
                case "+" =>
                    match ((lv, rv)) {
                        case (VStr(_), _) => VStr(toDisp(lv) + toDisp(rv))
                        case (_, VStr(_)) => VStr(toDisp(lv) + toDisp(rv))
                        case _ => arith(lv, rv)
                    }
                case "-" => arith2(lv, rv, 0)
                case "*" => arith2(lv, rv, 1)
                case "/" => arithDiv(lv, rv)
                case "%" => arithMod(lv, rv)
                case "==" => VBool(valueEq(lv, rv))
                case "!=" => VBool(!valueEq(lv, rv))
                case "<" => cmpBool(compareValues(lv, rv), 0, "<")
                case "<=" => cmpBool(compareValues(lv, rv), 1, "<=")
                case ">" => cmpBool(compareValues(lv, rv), 2, ">")
                case ">=" => cmpBool(compareValues(lv, rv), 3, ">=")
                case _ => throw EvalException(EBadOperand(op))
            }
        case ELog(op, l, r) =>
            let lv = eval(l, env)
            if (op == "&&") {
                if (!truthy(lv)) { lv } else { eval(r, env) }
            } else {
                if (truthy(lv)) { lv } else { eval(r, env) }
            }
        case ECoalesce(l, r) =>
            let lv = eval(l, env)
            match (lv) {
                case VNull => eval(r, env)
                case VUndef => eval(r, env)
                case _ => lv
            }
        case ETernary(c, t, f) =>
            if (truthy(eval(c, env))) { eval(t, env) } else { eval(f, env) }
        case EMember(obj, propName, optional) =>
            memberGet(eval(obj, env), propName, optional: optional)
        case ECall(name, args) =>
            let vs = ArrayList<Value>()
            for (a in args) { vs.add(eval(a, env)) }
            callBuiltin(name, vs)
    }
}

func arith2(l: Value, r: Value, which: Int64): Value {
    let ln = toNum(l)
    let rn = toNum(r)
    if (which == 1) { VNum(ln * rn) } else { VNum(ln - rn) }
}

func arithMod(l: Value, r: Value): Value {
    VNum(fmod(toNum(l), toNum(r)))
}

func arithDiv(l: Value, r: Value): Value {
    VNum(toNum(l) / toNum(r))
}

func cmpBool(c: Option<Int64>, which: Int64, op: String): Value {
    match (c) {
        case None => VBool(false)
        case Some(x) =>
            match (which) {
                case 0 => VBool(x < 0)
                case 1 => VBool(x <= 0)
                case 2 => VBool(x > 0)
                case _ => VBool(x >= 0)
            }
    }
}

// ===== Instr enum 指令集 =====

public enum Instr {
    | PushConst(Value)
    | LoadVar(String)
    | OpAdd
    | OpSub
    | OpMul
    | OpDiv
    | OpMod
    | OpConcat
    | OpEq
    | OpNe
    | OpLt
    | OpLte
    | OpGt
    | OpGte
    | OpNot
    | OpNeg
    | OpPos
    | Dup
    | Pop
    | Jump(Int64)
    | JumpIfFalse(Int64)
    | JumpIfTrue(Int64)
    | JumpIfNotNullish(Int64)
    | LoadMember(String)
    | LoadMemberSafe(String)
    | Call(String, Int64)
    | Halt
}

// ===== 编译器：AST → 指令序列 =====

public func compile(e: Expr): ArrayList<Instr> {
    let code = ArrayList<Instr>()
    compileInto(e, code)
    code.add(Halt)
    code
}

func compileInto(e: Expr, code: ArrayList<Instr>): Unit {
    match (e) {
        case ENum(n) => code.add(PushConst(VNum(n)))
        case EStr(s) => code.add(PushConst(VStr(s)))
        case EBool(b) => code.add(PushConst(VBool(b)))
        case ENull => code.add(PushConst(VNull))
        case EUndefLit => code.add(PushConst(VUndef))
        case EVar(name) => code.add(LoadVar(name))
        case EUn(op, x) =>
            compileInto(x, code)
            if (op == "!") { code.add(OpNot) }
            else if (op == "-") { code.add(OpNeg) }
            else { code.add(OpPos) }
        case EBin(op, l, r) =>
            compileInto(l, code)
            compileInto(r, code)
            emitBin(op, code)
        case ELog(op, l, r) =>
            compileInto(l, code)
            code.add(Dup)
            if (op == "&&") {
                let jf = code.size
                code.add(JumpIfFalse(0))
                code.add(Pop)
                compileInto(r, code)
                patch(code, jf, code.size)
            } else {
                let jt = code.size
                code.add(JumpIfTrue(0))
                code.add(Pop)
                compileInto(r, code)
                patch(code, jt, code.size)
            }
        case ECoalesce(l, r) =>
            compileInto(l, code)
            code.add(Dup)
            let jn = code.size
            code.add(JumpIfNotNullish(0))
            code.add(Pop)
            compileInto(r, code)
            patch(code, jn, code.size)
        case ETernary(c, t, f) =>
            compileInto(c, code)
            let jf = code.size
            code.add(JumpIfFalse(0))
            compileInto(t, code)
            let jend = code.size
            code.add(Jump(0))
            patch(code, jf, code.size)
            compileInto(f, code)
            patch(code, jend, code.size)
        case EMember(obj, propName, optional) =>
            compileInto(obj, code)
            if (optional) { code.add(LoadMemberSafe(propName)) } else { code.add(LoadMember(propName)) }
        case ECall(name, args) =>
            for (a in args) { compileInto(a, code) }
            code.add(Call(name, Int64(args.size)))
    }
}

func emitBin(op: String, code: ArrayList<Instr>): Unit {
    if (op == "+") { code.add(OpConcat) }
    else if (op == "-") { code.add(OpSub) }
    else if (op == "*") { code.add(OpMul) }
    else if (op == "/") { code.add(OpDiv) }
    else if (op == "%") { code.add(OpMod) }
    else if (op == "==") { code.add(OpEq) }
    else if (op == "!=") { code.add(OpNe) }
    else if (op == "<") { code.add(OpLt) }
    else if (op == "<=") { code.add(OpLte) }
    else if (op == ">") { code.add(OpGt) }
    else if (op == ">=") { code.add(OpGte) }
    else { throw EvalException(EBadOperand(op)) }
}

func patch(code: ArrayList<Instr>, at: Int64, target: Int64): Unit {
    match (code[at]) {
        case Jump(_) => code[at] = Jump(target)
        case JumpIfFalse(_) => code[at] = JumpIfFalse(target)
        case JumpIfTrue(_) => code[at] = JumpIfTrue(target)
        case JumpIfNotNullish(_) => code[at] = JumpIfNotNullish(target)
        case _ => ()
    }
}

// ===== VM 解释循环 =====

func stackPop(stack: ArrayList<Value>): Value {
    let v = stack[stack.size - 1]
    stack.remove(at: stack.size - 1)
    v
}

func stackTop(stack: ArrayList<Value>): Value {
    stack[stack.size - 1]
}

// 栈承载操作数，env 为作用域变量表；编译产物以 Halt 结尾，停机时栈顶即结果值。
public func exec(code: ArrayList<Instr>, env: Env): Value {
    let stack = ArrayList<Value>()
    var pc: Int64 = 0
    while (true) {
        match (code[pc]) {
            case Halt => return stackTop(stack)
            case PushConst(v) => stack.add(v)
            case LoadVar(name) =>
                match (env.get(name)) {
                    case Some(v) => stack.add(v)
                    case None => throw EvalException(EUndefinedVar(name))
                }
            case OpAdd => binArith(stack, 0)
            case OpSub => binArith(stack, 1)
            case OpMul => binArith(stack, 2)
            case OpDiv =>
                let r = stackPop(stack)
                let l = stackPop(stack)
                stack.add(VNum(toNum(l) / toNum(r)))
            case OpMod =>
                let r = stackPop(stack)
                let l = stackPop(stack)
                stack.add(VNum(fmod(toNum(l), toNum(r))))
            case OpConcat =>
                let r = stackPop(stack)
                let l = stackPop(stack)
                match ((l, r)) {
                    case (VStr(_), _) => stack.add(VStr(toDisp(l) + toDisp(r)))
                    case (_, VStr(_)) => stack.add(VStr(toDisp(l) + toDisp(r)))
                    case _ => stack.add(VNum(toNum(l) + toNum(r)))
                }
            case OpEq =>
                let r = stackPop(stack)
                let l = stackPop(stack)
                stack.add(VBool(valueEq(l, r)))
            case OpNe =>
                let r = stackPop(stack)
                let l = stackPop(stack)
                stack.add(VBool(!valueEq(l, r)))
            case OpLt => cmpInstr(stack, 0)
            case OpLte => cmpInstr(stack, 1)
            case OpGt => cmpInstr(stack, 2)
            case OpGte => cmpInstr(stack, 3)
            case OpNot =>
                let v = stackPop(stack)
                stack.add(VBool(!truthy(v)))
            case OpNeg =>
                let v = stackPop(stack)
                stack.add(VNum(-toNum(v)))
            case OpPos =>
                let v = stackPop(stack)
                stack.add(VNum(toNum(v)))
            case Dup => stack.add(stackTop(stack))
            case Pop => let _ = stackPop(stack)
            case Jump(t) => pc = t; continue
            case JumpIfFalse(t) =>
                let v = stackPop(stack)
                if (!truthy(v)) { pc = t; continue }
            case JumpIfTrue(t) =>
                let v = stackPop(stack)
                if (truthy(v)) { pc = t; continue }
            case JumpIfNotNullish(t) =>
                let v = stackPop(stack)
                match (v) {
                    case VNull => ()
                    case VUndef => ()
                    case _ => stack.add(v); pc = t; continue
                }
            case LoadMember(propName) =>
                let base = stackPop(stack)
                stack.add(memberGet(base, propName, optional: false))
            case LoadMemberSafe(propName) =>
                let base = stackPop(stack)
                stack.add(memberGet(base, propName, optional: true))
            case Call(name, argc) =>
                let args = ArrayList<Value>()
                var i = argc
                while (i > 0) {
                    args.add(stackPop(stack))
                    i = i - 1
                }
                // 弹出序为栈序（逆参数序），翻转为调用参数序
                let rev = ArrayList<Value>()
                var j = args.size - 1
                while (j >= 0) {
                    rev.add(args[j])
                    j = j - 1
                }
                stack.add(callBuiltin(name, rev))
        }
        pc = pc + 1
    }
    // 不可达：Halt 必然 return
    throw EvalException(EBadOperand("unreachable"))
}

func binArith(stack: ArrayList<Value>, which: Int64): Unit {
    let r = stackPop(stack)
    let l = stackPop(stack)
    match (which) {
        case 0 => stack.add(VNum(toNum(l) + toNum(r)))
        case 1 => stack.add(VNum(toNum(l) - toNum(r)))
        case _ => stack.add(VNum(toNum(l) * toNum(r)))
    }
}

func cmpInstr(stack: ArrayList<Value>, which: Int64): Unit {
    let r = stackPop(stack)
    let l = stackPop(stack)
    match (compareValues(l, r)) {
        case None => stack.add(VBool(false))
        case Some(x) =>
            match (which) {
                case 0 => stack.add(VBool(x < 0))
                case 1 => stack.add(VBool(x <= 0))
                case 2 => stack.add(VBool(x > 0))
                case _ => stack.add(VBool(x >= 0))
            }
    }
}

// run_pair：树遍历与 VM 双轨求值，返回 (tree, vm) 结果对照
public enum PairOutcome {
    | POk(Value, Value)
    | PErr(EvalError, EvalError)
}

public func runPair(e: Expr, env: Env): PairOutcome {
    let a: Value
    try {
        a = eval(e, env)
    } catch (ex: EvalException) {
        let b: Value
        try {
            b = exec(compile(e), env)
            return PErr(ex.error(), EvalError.EBadOperand("tree-err-but-vm-ok"))
        } catch (ex2: EvalException) {
            return PErr(ex.error(), ex2.error())
        }
    }
    let b: Value
    try {
        b = exec(compile(e), env)
        return POk(a, b)
    } catch (ex2: EvalException) {
        return PErr(EvalError.EBadOperand("vm-err-but-tree-ok"), ex2.error())
    }
}
