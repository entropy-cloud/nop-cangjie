// eql_subset 原型：EQL 查询语言 → SQL 生成（对齐 nop-moonbit examples/prototypes/eql_subset）。
// 覆盖：词法（标识符/字符串/整数/运算符）、递归下降解析（SELECT..FROM..WHERE）、
// AST、SQL 生成（Postgres 参数占位）、事务驱动器。
// Cangjie 移植说明：ParseOutcome 为 (ast, errors) 双轨（不 fail-fast，收集全部错误）；
// Driver 的 with_tx 用 lambda 承载（MoonBit raise → Cangjie 事务异常模拟为状态位）。
package eql_subset

import value_and_errors.*
import std.collection.ArrayList
import std.convert.*
import std.collection.HashMap

public enum Dialect {
    | DPostgres
    | DMySQL
}

// Res：双轨返回（本地定义）
public enum Res<T, E> {
    | Ok(T)
    | Err(E)
}

// ===== 词法 =====

public enum TokKind {

    | TIdent
    | TStr
    | TInt
    | TOp
    | TComma
    | TLParen
    | TRParen
    | TDot
    | TStar
    public operator func ==(that: TokKind): Bool {
        match ((this, that)) {
            case (TIdent, TIdent) => true
            case (TStr, TStr) => true
            case (TInt, TInt) => true
            case (TOp, TOp) => true
            case (TComma, TComma) => true
            case (TLParen, TLParen) => true
            case (TRParen, TRParen) => true
            case (TDot, TDot) => true
            case (TStar, TStar) => true
            case _ => false
        }
    }}

public struct Tok {
    let kind: TokKind
    let text: String
    let pos: Int64
    public init(kind: TokKind, text: String, pos: Int64) {
        this.kind = kind
        this.text = text
        this.pos = pos
    }
    public func kindV(): TokKind { kind }
    public func textV(): String { text }
    public func posV(): Int64 { pos }
}

public struct ParseError {
    let pos: Int64
    let msg: String
    public init(pos: Int64, msg: String) {
        this.pos = pos
        this.msg = msg
    }
    public func describe(): String {
        "@${pos}: ${msg}"
    }
}

// lex：输入 → token 序列（错误以 ParseError 追加，继续尽力扫描）
public func lex(src: String, errors: ArrayList<ParseError>): ArrayList<Tok> {
    let toks = ArrayList<Tok>()
    let chars = src.toRuneArray()
    var i: Int64 = 0
    while (i < chars.size) {
        let c = chars[i]
        if (c == r' ' || c == r'\t' || c == r'\n' || c == r'\r') {
            i = i + 1
            continue
        }
        if (c.isAsciiLetter() || c == r'_') {
            let start = i
            while (i < chars.size) {
                let d = chars[i]
                if (d.isAsciiLetter() || d.isAsciiNumber() || d == r'_') { i = i + 1 } else { break }
            }
            toks.add(Tok(TIdent, src[start..i], start))
            continue
        }
        if (c.isAsciiNumber()) {
            let start = i
            while (i < chars.size && chars[i].isAsciiNumber()) { i = i + 1 }
            toks.add(Tok(TInt, src[start..i], start))
            continue
        }
        if (c == r'\'') {
            let start = i
            i = i + 1
            let sb = StringBuilder()
            var closed = false
            while (i < chars.size) {
                let d = chars[i]
                if (d == r'\\') {
                    i = i + 1
                    if (i < chars.size) { sb.append(chars[i].toString()) }
                    i = i + 1
                    continue
                }
                if (d == r'\'') {
                    i = i + 1
                    closed = true
                    break
                }
                sb.append(d.toString())
                i = i + 1
            }
            if (!closed) {
                errors.add(ParseError(start, "unterminated string"))
            }
            toks.add(Tok(TStr, sb.toString(), start))
            continue
        }
        if (c == r'(') { toks.add(Tok(TLParen, "(", i)); i = i + 1; continue }
        if (c == r')') { toks.add(Tok(TRParen, ")", i)); i = i + 1; continue }
        if (c == r',') { toks.add(Tok(TComma, ",", i)); i = i + 1; continue }
        if (c == r'.') { toks.add(Tok(TDot, ".", i)); i = i + 1; continue }
        if (c == r'*') { toks.add(Tok(TStar, "*", i)); i = i + 1; continue }
        // 双字符运算符
        if (i + 1 < chars.size) {
            let two = src[i..i + 2]
            if (two == ">=" || two == "<=" || two == "!=" || two == "<>") {
                toks.add(Tok(TOp, two, i))
                i = i + 2
                continue
            }
        }
        if (c == r'=' || c == r'<' || c == r'>') {
            toks.add(Tok(TOp, c.toString(), i))
            i = i + 1
            continue
        }
        errors.add(ParseError(i, "unexpected char '${c}'"))
        i = i + 1
    }
    toks
}

// ===== AST =====

public enum CmpOp {
    | CmpEq
    | CmpNe
    | CmpLt
    | CmpLe
    | CmpGt
    | CmpGe
}

public enum Expr {
    | EColumn(String)
    | EField(String, String)
    | ELitV(Value)
    | EStrLit(String)
    | EIntLit(Int64)
}

public enum Cond {
    | Compare(Expr, CmpOp, Expr)
    | And(Cond, Cond)
    | Or(Cond, Cond)
    | In(Expr, ArrayList<Value>)
    | IsNull(Expr)
    | IsNotNull(Expr)
    | Like(Expr, String)
}

public struct Select {
    let entity: String
    let fields: ArrayList<String>
    let whereCond: Option<Cond>
    public init(entity: String, fields: ArrayList<String>, whereCond: Option<Cond>) {
        this.entity = entity
        this.fields = fields
        this.whereCond = whereCond
    }
    public func entityV(): String { entity }
    public func fieldsV(): ArrayList<String> { fields }
    public func whereV(): Option<Cond> { whereCond }
}

public struct ParseOutcome {
    let ast: Option<Select>
    let errors: ArrayList<ParseError>
    public init(ast: Option<Select>, errors: ArrayList<ParseError>) {
        this.ast = ast
        this.errors = errors
    }
    public func hasErrors(): Bool { errors.size > 0 }
}

// ===== 解析（递归下降） =====

class TokenCursor {
    let toks: ArrayList<Tok>
    var i: Int64
    let errors: ArrayList<ParseError>
    init(toks: ArrayList<Tok>, errors: ArrayList<ParseError>) {
        this.toks = toks
        this.i = 0
        this.errors = errors
    }
    func peek(): Option<Tok> {
        if (i < toks.size) { Some(toks[i]) } else { None<Tok> }
    }
    func next(): Option<Tok> {
        let t = peek()
        if (t.isSome()) { i = i + 1 }
        t
    }
    func expect(kind: TokKind, text!: String = ""): Option<Tok> {
        match (peek()) {
            case Some(t) =>
                if (t.kindV() == kind && (text == "" || t.textV() == text)) {
                    i = i + 1
                    return Some(t)
                }
                errors.add(ParseError(t.posV(), "expected ${if (text == "") { "token" } else { text }}, got '${t.textV()}'"))
                None<Tok>
            case None =>
                errors.add(ParseError(-1, "unexpected end"))
                None<Tok>
        }
    }
}

func keywordAt(t: Option<Tok>, kw: String): Bool {
    match (t) {
        case Some(tok) => tok.kindV() == TIdent && tok.textV() == kw
        case None => false
    }
}

public func parse(src: String): ParseOutcome {
    let errors = ArrayList<ParseError>()
    let toks = lex(src, errors)
    let c = TokenCursor(toks, errors)
    // SELECT
    if (keywordAt(c.peek(), "SELECT")) {
        let _ = c.next()
    } else {
        errors.add(ParseError(0, "expected SELECT"))
        return ParseOutcome(None<Select>, errors)
    }
    // 字段列表（* 或 ident(, ident)*）
    let fields = ArrayList<String>()
    match (c.peek()) {
        case Some(t) =>
            if (t.kindV() == TStar) {
                let _ = c.next()
                fields.add("*")
            } else {
                collectFields(c, fields)
            }
        case None => errors.add(ParseError(-1, "unexpected end after SELECT"))
    }
    // FROM entity
    if (keywordAt(c.next(), "FROM")) {
        match (c.expect(TIdent)) {
            case Some(e) =>
                let ast = Select(e.textV(), fields, parseWhere(c))
                return ParseOutcome(Some(ast), errors)
            case None => return ParseOutcome(None<Select>, errors)
        }
    }
    errors.add(ParseError(-1, "expected FROM"))
    ParseOutcome(None<Select>, errors)
}

func collectFields(c: TokenCursor, fields: ArrayList<String>): Unit {
    while (true) {
        match (c.expect(TIdent)) {
            case Some(t) => fields.add(t.textV())
            case None => return
        }
        match (c.peek()) {
            case Some(t) =>
                if (t.kindV() == TComma) { let _ = c.next(); continue }
                return
            case None => return
        }
    }
}

func parseWhere(c: TokenCursor): Option<Cond> {
    if (!keywordAt(c.peek(), "WHERE")) {
        return None<Cond>
    }
    let _ = c.next()
    Some(parseOr(c))
}

func parseOr(c: TokenCursor): Cond {
    let left = parseAnd(c)
    if (keywordAt(c.peek(), "OR")) {
        let _ = c.next()
        return Cond.Or(left, parseOr(c))
    }
    left
}

func parseAnd(c: TokenCursor): Cond {
    let left = parseAtom(c)
    if (keywordAt(c.peek(), "AND")) {
        let _ = c.next()
        return Cond.And(left, parseAnd(c))
    }
    left
}

func parseAtom(c: TokenCursor): Cond {
    // '(' cond ')' 或谓词
    match (c.peek()) {
        case Some(t) =>
            if (t.kindV() == TLParen) {
                let _ = c.next()
                let inner = parseOr(c)
                let _ = c.expect(TRParen)
                return inner
            }
        case None =>
            c.errors.add(ParseError(-1, "unexpected end"))
            return Cond.IsNull(Expr.EStrLit("?"))
    }
    let left = parseExpr(c)
    // IS [NOT] NULL
    if (keywordAt(c.peek(), "IS")) {
        let _ = c.next()
        if (keywordAt(c.peek(), "NOT")) {
            let _ = c.next()
            let _ = c.expect(TIdent, text: "NULL")
            return Cond.IsNotNull(left)
        }
        let _ = c.expect(TIdent, text: "NULL")
        return Cond.IsNull(left)
    }
    // [NOT] IN (v1, v2...)
    let notIn = keywordAt(c.peek(), "NOT")
    if (notIn) {
        let _ = c.next()
    }
    if (keywordAt(c.peek(), "IN")) {
        let _ = c.next()
        let _ = c.expect(TLParen)
        let vals = ArrayList<Value>()
        while (true) {
            match (c.next()) {
                case Some(t) =>
                    if (t.kindV() == TStr) { vals.add(VStr(t.textV())) }
                    else if (t.kindV() == TInt) {
                        match (Int64.tryParse(t.textV())) {
                            case Some(n) => vals.add(VInt(n))
                            case None => c.errors.add(ParseError(t.posV(), "bad int"))
                        }
                    } else {
                        c.errors.add(ParseError(t.posV(), "expected literal in IN list"))
                    }
                case None => break
            }
            match (c.peek()) {
                case Some(t) =>
                    if (t.kindV() == TComma) { let _ = c.next(); continue }
                    break
                case None => break
            }
        }
        let _ = c.expect(TRParen)
        return Cond.In(left, vals)
    }
    if (notIn) {
        c.errors.add(ParseError(-1, "expected IN after NOT"))
    }
    // LIKE
    if (keywordAt(c.peek(), "LIKE")) {
        let _ = c.next()
        match (c.expect(TStr)) {
            case Some(t) => return Cond.Like(left, t.textV())
            case None => return Cond.Like(left, "%")
        }
    }
    // 比较
    match (c.expect(TOp)) {
        case Some(t) =>
            let op = match (t.textV()) {
                case "=" => CmpEq
                case "!=" => CmpNe
                case "<>" => CmpNe
                case "<" => CmpLt
                case "<=" => CmpLe
                case ">" => CmpGt
                case ">=" => CmpGe
                case _ => CmpEq
            }
            let right = parseExpr(c)
            return Cond.Compare(left, op, right)
        case None => return Cond.IsNull(left)
    }
}

func parseExpr(c: TokenCursor): Expr {
    match (c.next()) {
        case Some(t) =>
            match (t.kindV()) {
                case TIdent => columnOrField(c, t.textV())
                case TStr => Expr.EStrLit(t.textV())
                case TInt =>
                    match (Int64.tryParse(t.textV())) {
                        case Some(n) => Expr.EIntLit(n)
                        case None => Expr.EIntLit(0)
                    }
                case _ =>
                    c.errors.add(ParseError(t.posV(), "expected expression"))
                    Expr.EStrLit("?")
            }
        case None =>
            c.errors.add(ParseError(-1, "unexpected end"))
            Expr.EStrLit("?")
    }
}

func columnOrField(c: TokenCursor, first: String): Expr {
    // a.b 形式
    match (c.peek()) {
        case Some(t) =>
            if (t.kindV() == TDot) {
                let _ = c.next()
                match (c.expect(TIdent)) {
                    case Some(t2) => return Expr.EField(first, t2.textV())
                    case None => return Expr.EColumn(first)
                }
            }
        case None => ()
    }
    Expr.EColumn(first)
}

// ===== SQL 生成 =====

public struct SqlDesc {
    let sql: String
    let values: ArrayList<Value>
    public init(sql: String, values: ArrayList<Value>) {
        this.sql = sql
        this.values = values
    }
    public func sqlText(): String { sql }
    public func paramValues(): ArrayList<Value> { values }
}

func opText(op: CmpOp): String {
    match (op) {
        case CmpEq => "="
        case CmpNe => "<>"
        case CmpLt => "<"
        case CmpLe => "<="
        case CmpGt => ">"
        case CmpGe => ">="
    }
}

func exprText(e: Expr, params: ArrayList<Value>): String {
    match (e) {
        case EColumn(n) => n
        case EField(a, b) => "${a}.${b}"
        case EStrLit(s) =>
            params.add(VStr(s))
            "$${params.size}"
        case EIntLit(n) =>
            params.add(VInt(n))
            "$${params.size}"
        case ELitV(v) =>
            params.add(v)
            "$${params.size}"
    }
}

func condText(c: Cond, params: ArrayList<Value>): String {
    match (c) {
        case Compare(l, op, r) =>
            "${exprText(l, params)} ${opText(op)} ${exprText(r, params)}"
        case And(a, b) => "(${condText(a, params)} AND ${condText(b, params)})"
        case Or(a, b) => "(${condText(a, params)} OR ${condText(b, params)})"
        case In(e, vals) =>
            let sb = StringBuilder()
            sb.append("${exprText(e, params)} IN (")
            var i = 0
            for (v in vals) {
                if (i > 0) { sb.append(",") }
                params.add(v)
                sb.append("$${params.size}")
                i = i + 1
            }
            sb.append(")")
            sb.toString()
        case IsNull(e) => "${exprText(e, params)} IS NULL"
        case IsNotNull(e) => "${exprText(e, params)} IS NOT NULL"
        case Like(e, pattern) =>
            params.add(VStr(pattern))
            "${exprText(e, params)} LIKE $${params.size}"
    }
}

// gen_sql：Select → SQL 描述（Postgres 占位符风格）
public func genSql(s: Select, dialect: Dialect): SqlDesc {
    let params = ArrayList<Value>()
    let sb = StringBuilder()
    sb.append("SELECT ")
    if (s.fieldsV().size == 0) {
        sb.append("*")
    } else {
        var i = 0
        for (f in s.fieldsV()) {
            if (i > 0) { sb.append(", ") }
            sb.append(f)
            i = i + 1
        }
    }
    sb.append(" FROM ${s.entityV()}")
    match (s.whereV()) {
        case Some(w) =>
            sb.append(" WHERE ")
            sb.append(condText(w, params))
        case None => ()
    }
    SqlDesc(sb.toString(), params)
}

// ===== 事务驱动器 =====

public class Driver {
    public var inTx: Bool
    public var txDepth: Int64
    public var committed: Int64
    public var rolledBack: Int64
    public init() {
        inTx = false
        txDepth = 0
        committed = 0
        rolledBack = 0
    }

    public func query(sql: String): ArrayList<String> {
        // 原型驱动器：返回空行集
        let rows = ArrayList<String>()
        rows.add(sql)
        rows
    }
}

// with_tx：事务包装；body 抛异常则回滚，否则提交（Nop 事务语义面）
public func withTx(d: Driver, body: () -> Unit): Unit {
    let wasInTx = d.inTx
    d.inTx = true
    d.txDepth = d.txDepth + 1
    try {
        body()
        d.txDepth = d.txDepth - 1
        if (d.txDepth == 0) {
            d.inTx = false
            d.committed = d.committed + 1
        }
    } catch (e: NopException) {
        d.txDepth = d.txDepth - 1
        if (d.txDepth == 0) {
            d.inTx = false
        }
        d.rolledBack = d.rolledBack + 1
        throw e // rethrow，与 MoonBit raise 传播一致
    }
    let _ = wasInTx
}
