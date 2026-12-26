// WI26 原型：Value enum + Dec 定点 + 提升表 + 双轨 equals（对齐 nop-moonbit examples/prototypes/value_and_errors）
// Cangjie 移植说明：MoonBit `struct` → Cangjie `struct`；`enum` → `enum`；
// `Result[T,E]` → 自定义 `Res` enum；Json 序列化边界改为手工 repr 拼接，
// 显式保留整数/定点文本（不走 Float64 精度），对应 MoonBit Json::number(repr=...) 语义面。
package value_and_errors

import std.collection.ArrayList
import std.convert.*
import std.collection.HashMap

// ===== Dec 十进制定点：unscaled * 10^-scale（对应 Java BigDecimal 语义面） =====

public struct Dec <: Equatable<Dec> {
    let unscaled: Int64
    let scale: Int64

    public init(unscaled: Int64, scale: Int64) {
        this.unscaled = unscaled
        this.scale = scale
    }

    public func unscaledValue(): Int64 { unscaled }
    public func scaleValue(): Int64 { scale }

    public operator func ==(that: Dec): Bool {
        unscaled == that.unscaled && scale == that.scale
    }
}

func pow10(n: Int64): Int64 {
    var r: Int64 = 1
    for (_i in 0..n) {
        r = r * 10
    }
    r
}

func toRunes(s: String): Array<Rune> {
    s.toRuneArray()
}

func digitVal(c: Rune): Int64 {
    Int64(UInt32(c)) - 48
}

// 解析纯整数字符串（可带负号）→ Option<Int64>
func int64FromDigits(s: String): Option<Int64> {
    let cs = toRunes(s)
    var neg = false
    var start = 0
    if (cs.size > 0 && cs[0] == r'-') {
        neg = true
        start = 1
    }
    var v: Int64 = 0
    for (i in start..cs.size) {
        let c = cs[i]
        if (c.isAsciiNumber()) {
            v = v * 10 + digitVal(c)
        } else {
            return None<Int64>
        }
    }
    Some(if (neg) { -v } else { v })
}

// 解析十进制字符串（可选负号、可选小数部分；不支持指数形式）→ Option<Dec>
public func decParse(s: String): Option<Dec> {
    let cs = toRunes(s)
    var dot = false
    var scale: Int64 = 0
    let sb = StringBuilder()
    for (i in 0..cs.size) {
        let c = cs[i]
        if (c == r'.') {
            if (dot) { return None<Dec> }
            dot = true
        } else if (c == r'-') {
            if (i != 0) { return None<Dec> }
            sb.append("-")
        } else if (c.isAsciiNumber()) {
            sb.append(c.toString())
            if (dot) { scale = scale + 1 }
        } else {
            return None<Dec>
        }
    }
    match (int64FromDigits(sb.toString())) {
        case Some(u) => Some(Dec(u, scale))
        case None => None<Dec>
    }
}

// 定点 → 字符串（保留 scale，等价 BigDecimal.toPlainString）
public func decToString(d: Dec): String {
    let neg = d.unscaledValue() < 0
    let mag = if (neg) { -d.unscaledValue() } else { d.unscaledValue() }
    let sb = StringBuilder()
    if (neg) { sb.append("-") }
    if (d.scaleValue() == 0) {
        sb.append("${mag}")
    } else {
        let base = pow10(d.scaleValue())
        let intPart = mag / base
        var rem = mag % base
        sb.append("${intPart}")
        sb.append(".")
        for (j in 0..d.scaleValue()) {
            let k = d.scaleValue() - j
            let p = pow10(k - 1)
            let digit = rem / p % 10
            if (digit >= 0 && digit <= 9) {
                sb.append(Rune(UInt32(digit + 48)).toString())
            } else {
                sb.append("?")
            }
            rem = rem - digit * p
        }
    }
    sb.toString()
}

// 两定点对齐到同一 scale 后的 unscaled 对（不改变数值）
func decAligned(a: Dec, b: Dec): (Int64, Int64) {
    if (a.scaleValue() == b.scaleValue()) {
        (a.unscaledValue(), b.unscaledValue())
    } else if (a.scaleValue() < b.scaleValue()) {
        (a.unscaledValue() * pow10(b.scaleValue() - a.scaleValue()), b.unscaledValue())
    } else {
        (a.unscaledValue(), b.unscaledValue() * pow10(a.scaleValue() - b.scaleValue()))
    }
}

// 数值比较：compareTo 语义（scale 不敏感）
public func decCompare(a: Dec, b: Dec): Int64 {
    let (ua, ub) = decAligned(a, b)
    if (ua < ub) { -1 } else if (ua > ub) { 1 } else { 0 }
}

// 加法：scale 取两者较大值
public func decAdd(a: Dec, b: Dec): Dec {
    let (ua, ub) = decAligned(a, b)
    Dec(ua + ub, if (a.scaleValue() > b.scaleValue()) { a.scaleValue() } else { b.scaleValue() })
}

// 减法：scale 取两者较大值
public func decSub(a: Dec, b: Dec): Dec {
    let (ua, ub) = decAligned(a, b)
    Dec(ua - ub, if (a.scaleValue() > b.scaleValue()) { a.scaleValue() } else { b.scaleValue() })
}

// 乘法：scale 为两者之和（BigDecimal.multiply 语义）
public func decMul(a: Dec, b: Dec): Dec {
    Dec(a.unscaledValue() * b.unscaledValue(), a.scaleValue() + b.scaleValue())
}

// HALF_UP：away from zero（等价 Java RoundingMode.HALF_UP）
func divHalfUp(num: Int64, den: Int64): Int64 {
    let neg = (num < 0) != (den < 0)
    let n = if (num < 0) { -num } else { num }
    let d = if (den < 0) { -den } else { den }
    let q = n / d
    let r = n % d
    let q2 = if (r * 2 >= d) { q + 1 } else { q }
    if (neg) { -q2 } else { q2 }
}

// HALF_EVEN：银行家舍入（等价 Java RoundingMode.HALF_EVEN）
func divHalfEven(num: Int64, den: Int64): Int64 {
    let neg = (num < 0) != (den < 0)
    let n = if (num < 0) { -num } else { num }
    let d = if (den < 0) { -den } else { den }
    let q = n / d
    let r = n % d
    let twice = r * 2
    let q2 = if (twice > d) { q + 1 }
             else if (twice < d) { q }
             else if (q % 2 == 0) { q }
             else { q + 1 }
    if (neg) { -q2 } else { q2 }
}

// 除法：结果舍入到目标 scale，HALF_UP
public func decDiv(a: Dec, b: Dec, scale!: Int64): Dec {
    let num = a.unscaledValue() * pow10(b.scaleValue()) * pow10(scale)
    let den = b.unscaledValue() * pow10(a.scaleValue())
    Dec(divHalfUp(num, den), scale)
}

// 除法：结果舍入到目标 scale，HALF_EVEN
public func decDivHalfEven(a: Dec, b: Dec, scale!: Int64): Dec {
    let num = a.unscaledValue() * pow10(b.scaleValue()) * pow10(scale)
    let den = b.unscaledValue() * pow10(a.scaleValue())
    Dec(divHalfEven(num, den), scale)
}

// ===== Value：统一动态值（Java Object 万能值的对应物） =====

public enum Value {
    | VNull
    | VBool(Bool)
    | VInt(Int64)
    | VDec(Dec)
    | VStr(String)
    | VList(ArrayList<Value>)
    | VMap(HashMap<String, Value>)
}

// 数值类别（MathHelper.getNumericType 的最小投影：INT/DEC 两档）
public enum NumKind {
    | KInt
    | KDec
}

// 单值数值类别；非数值返回 None
public func numKind(v: Value): Option<NumKind> {
    match (v) {
        case VInt(_) => Some(KInt)
        case VDec(_) => Some(KDec)
        case _ => None<NumKind>
    }
}

// 二元提升表：Int+Int → Int；任何一侧是 Dec → Dec；任一侧非数值 → None
public func promote(a: Value, b: Value): Option<NumKind> {
    match ((numKind(a), numKind(b))) {
        case (Some(KInt), Some(KInt)) => Some(KInt)
        case (Some(_), Some(_)) => Some(KDec)
        case _ => None<NumKind>
    }
}

// Value → Dec（VInt 提升 scale=0；非数值 None）
public func toDec(v: Value): Option<Dec> {
    match (v) {
        case VInt(i) => Some(Dec(i, 0))
        case VDec(d) => Some(d)
        case _ => None<Dec>
    }
}

// 数值加法（提升后运算；任一侧非数值 → None，对应 Java 侧返回 NaN 的逃逸口）
public func valueAdd(a: Value, b: Value): Option<Value> {
    match (promote(a, b)) {
        case Some(KInt) =>
            match ((a, b)) {
                case (VInt(x), VInt(y)) => Some(VInt(x + y))
                case _ => None<Value>
            }
        case Some(KDec) =>
            match ((toDec(a), toDec(b))) {
                case (Some(x), Some(y)) => Some(VDec(decAdd(x, y)))
                case _ => None<Value>
            }
        case None => None<Value>
    }
}

// 数值比较：数值按提升后 compareTo；字符串按字典序；不可比 → None
public func valueCompare(a: Value, b: Value): Option<Int64> {
    match ((a, b)) {
        case (VStr(x), VStr(y)) =>
            Some(if (x < y) { -1 } else if (x > y) { 1 } else { 0 })
        case _ =>
            match (promote(a, b)) {
                case Some(KInt) =>
                    match ((a, b)) {
                        case (VInt(x), VInt(y)) =>
                            Some(if (x < y) { -1 } else if (x > y) { 1 } else { 0 })
                        case _ => None<Int64>
                    }
                case Some(KDec) =>
                    match ((toDec(a), toDec(b))) {
                        case (Some(x), Some(y)) => Some(decCompare(x, y))
                        case _ => None<Int64>
                    }
                case None => None<Int64>
            }
    }
}

// 数值感知相等（MathHelper.eq 语义面：走 compareTo，scale 不敏感）。
// 与 struct == 的逐字段相等（scale 敏感）显式区分——建模 Java BigDecimal.equals 的 scale 陷阱。
public func valueEq(a: Value, b: Value): Bool {
    match ((a, b)) {
        case (VNull, VNull) => true
        case (VBool(x), VBool(y)) => x == y
        case (VStr(x), VStr(y)) => x == y
        case (VInt(x), VInt(y)) => x == y
        case _ =>
            match ((toDec(a), toDec(b))) {
                case (Some(x), Some(y)) => decCompare(x, y) == 0
                case _ => false
            }
    }
}

// ===== 序列化边界：手工 repr 拼接（整数/定点文本精确，不走 Float64 精度） =====

func jsonQuote(s: String): String {
    let sb = StringBuilder()
    sb.append("\"")
    for (c in toRunes(s)) {
        if (c == r'"') {
            sb.append("\\\"")
        } else if (c == r'\\') {
            sb.append("\\\\")
        } else if (c == r'\n') {
            sb.append("\\n")
        } else {
            sb.append(c.toString())
        }
    }
    sb.append("\"")
    sb.toString()
}

// Value → JSON 文本：VInt/VDec 以 repr 输出精确文本（保留 scale，2^53 精度无损失）
public func toJson(v: Value): String {
    match (v) {
        case VNull => "null"
        case VBool(b) => if (b) { "true" } else { "false" }
        case VInt(i) => "${i}"
        case VDec(d) => decToString(d)
        case VStr(s) => jsonQuote(s)
        case VList(xs) =>
            let parts = ArrayList<String>()
            for (x in xs) { parts.add(toJson(x)) }
            "[" + joinStrings(parts, ",") + "]"
        case VMap(m) =>
            let keys = ArrayList<String>()
            for (k in m.keys()) { keys.add(k) }
            sortStrings(keys)
            let parts = ArrayList<String>()
            for (k in keys) {
                match (m.get(k)) {
                    case Some(val) => parts.add(jsonQuote(k) + ":" + toJson(val))
                    case None => ()
                }
            }
            "{" + joinStrings(parts, ",") + "}"
    }
}

func joinStrings(xs: ArrayList<String>, sep: String): String {
    let sb = StringBuilder()
    for (i in 0..xs.size) {
        if (i > 0) { sb.append(sep) }
        sb.append(xs[i])
    }
    sb.toString()
}

func sortStrings(xs: ArrayList<String>): Unit {
    // 简单插入排序（键集规模小）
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

// ===== 错误模型：ErrCtx + DaoError/EqlError + FailureBean =====

public struct ErrCtx {
    let loc: String
    let seq: Int64
    public init(loc!: String = "", seq!: Int64 = 0) {
        this.loc = loc
        this.seq = seq
    }
}

public class NopException <: Exception {
    let kind: String
    let ctx: ErrCtx
    let params: HashMap<String, Value>
    public init(kind: String, msg: String, ctx!: ErrCtx = ErrCtx()) {
        super(msg)
        this.kind = kind
        this.ctx = ctx
        this.params = HashMap<String, Value>()
    }
    public func kindName(): String { kind }
    public func context(): ErrCtx { ctx }
    public func putParam(k: String, v: Value): Unit { params.add(k, v) }
    public func getParam(k: String): Option<Value> { params.get(k) }
    public func code(): Option<String> {
        match (params.get("__code")) {
            case Some(VStr(s)) => Some(s)
            case _ => None<String>
        }
    }
    public func shouldRollback(): Bool {
        match (params.get("__rollback")) {
            case Some(VBool(b)) => b
            case _ => true
        }
    }
}

// FailureBean：NOP 平台错误响应的标准形态（errorCode/errorMsg/params）
public struct FailureBean {
    let errorCode: String
    let errorMsg: String
    let params: String
    public init(errorCode!: String, errorMsg!: String, params!: String = "{}") {
        this.errorCode = errorCode
        this.errorMsg = errorMsg
        this.params = params
    }
    public func describe(): String {
        "FailureBean{${errorCode}, ${errorMsg}}"
    }
}

// classify：NopException → 错误大类
public enum ErrorKind {
    | KDao
    | KEql
    | KOther
}

public func classify(e: NopException): ErrorKind {
    if (e.kindName().startsWith("nop.dao")) { KDao }
    else if (e.kindName().startsWith("nop.eql")) { KEql }
    else { KOther }
}

public func failureBean(e: NopException): FailureBean {
    let code = match (e.code()) { case Some(c) => c case None => e.kindName() }
    FailureBean(errorCode: code, errorMsg: e.message)
}

// check_to_one_prop：DAO 侧 to-one 关系校验（错误参数化 + loc/seq 上下文）
public func checkToOneProp(loc!: String, seq!: Int64, entityName!: String, propName!: String): Unit {
    // 原型：只有名字以 _ 结尾的属性视为 to-one；其余抛 PropNotToOneRelation
    if (!propName.endsWith("_")) {
        let e = NopException("nop.dao.PropNotToOneRelation",
            "prop ${propName} of ${entityName} is not a to-one relation", ctx: ErrCtx(loc: loc, seq: seq))
        e.putParam("entityName", VStr(entityName))
        e.putParam("propName", VStr(propName))
        throw e
    }
}

// parse_interval：EQL 侧 interval 单位校验
public func parseInterval(loc!: String, seq!: Int64, raw!: String): Unit {
    // 原型简化：raw 形如 "3day"，取尾部字母段并校验单位
    var letters = StringBuilder()
    for (c in toRunes(raw)) {
        if (c.isAsciiLetter()) { letters.append(c.toString()) }
    }
    let u = letters.toString()
    let ok = u == "day" || u == "hour" || u == "minute" || u == "second"
    if (!ok) {
        let e = NopException("nop.eql.InvalidIntervalUnit",
            "invalid interval unit: ${raw}", ctx: ErrCtx(loc: loc, seq: seq))
        e.putParam("value", VStr(raw))
        throw e
    }
}

// Res：双轨返回（成功值 / 失败载体），对应 MoonBit Result[T,E]
public enum Res<T, E> {
    | Ok(T)
    | Err(E)
}

public func resolvePropAsResult(entityName!: String, propName!: String): Res<String, FailureBean> {
    try {
        checkToOneProp(loc: "demo.cj:1", seq: 1, entityName: entityName, propName: propName)
        Ok("resolved:${entityName}.${propName}")
    } catch (e: NopException) {
        Err(failureBean(e))
    }
}

// ===== JSON 解析（最小递归下降，preserve_number_repr 语义面） =====

public func jsonRoundTrip(text: String): String {
    toJson(parseJsonText(text))
}

// 最小 JSON 解析：对象/数组/字符串/true/false/null/数字（数字按原文 repr 保留）
public func parseJsonText(text: String): Value {
    let chars = toRunes(text)
    var pos: Int64 = 0

    func skipWs(): Unit {
        while (pos < chars.size) {
            let c = chars[pos]
            if (c == r' ' || c == r'\t' || c == r'\n' || c == r'\r') { pos = pos + 1 } else { break }
        }
    }
    func parseStringR(): String {
        // 入口处 pos 指向 '"'
        pos = pos + 1
        let sb = StringBuilder()
        while (pos < chars.size) {
            let c = chars[pos]
            if (c == r'\\') {
                pos = pos + 1
                let e = chars[pos]
                if (e == r'n') { sb.append("\n") } else { sb.append(e.toString()) }
                pos = pos + 1
            } else if (c == r'"') {
                pos = pos + 1
                return sb.toString()
            } else {
                sb.append(c.toString())
                pos = pos + 1
            }
        }
        sb.toString()
    }
    func parseValue(): Value {
        skipWs()
        let c = chars[pos]
        if (c == r'{') {
            pos = pos + 1
            let m = HashMap<String, Value>()
            skipWs()
            if (chars[pos] == r'}') { pos = pos + 1; return VMap(m) }
            while (true) {
                skipWs()
                let k = parseStringR()
                skipWs()
                pos = pos + 1 // ':'
                let v = parseValue()
                m[k] = v
                skipWs()
                if (pos < chars.size && chars[pos] == r',') { pos = pos + 1 } else { pos = pos + 1; break }
            }
            return VMap(m)
        } else if (c == r'[') {
            pos = pos + 1
            let xs = ArrayList<Value>()
            skipWs()
            if (chars[pos] == r']') { pos = pos + 1; return VList(xs) }
            while (true) {
                xs.add(parseValue())
                skipWs()
                if (pos < chars.size && chars[pos] == r',') { pos = pos + 1 } else { pos = pos + 1; break }
            }
            return VList(xs)
        } else if (c == r'"') {
            return VStr(parseStringR())
        } else if (c == r't') {
            pos = pos + 4
            return VBool(true)
        } else if (c == r'f') {
            pos = pos + 5
            return VBool(false)
        } else if (c == r'n') {
            pos = pos + 4
            return VNull
        } else {
            // 数字：保留原文 repr；有 . 或 e/E → VDec，否则 VInt
            let start = pos
            var hasFrac = false
            while (pos < chars.size) {
                let d = chars[pos]
                if (d == r'.' || d == r'e' || d == r'E') { hasFrac = true }
                if (d.isAsciiNumber() || d == r'-' || d == r'+' || d == r'.' || d == r'e' || d == r'E') {
                    pos = pos + 1
                } else { break }
            }
            let repr = text[start..pos]
            if (hasFrac) {
                match (decParse(repr)) {
                    case Some(d2) => return VDec(d2)
                    case None =>
                        return VDec(Dec(match (Float64.tryParse(repr)) {
                            case Some(f) => Int64(f * 1000000.0)
                            case None => 0
                        }, 6))
                }
            }
            match (int64FromDigits(repr)) {
                case Some(i) => return VInt(i)
                case None =>
                    return VInt(match (Float64.tryParse(repr)) {
                        case Some(f) => Int64(f)
                        case None => 0
                    })
            }
        }
    }
    parseValue()
}
