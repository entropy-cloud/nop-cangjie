// porting_verify/error_model：域 suberror + ErrCtx 载荷 + Result 边界降级
// 对齐 nop-moonbit porting_verify/error_model（§5 主干 + §6 A-1…A-5 覆盖点）
package error_model

import std.collection.HashMap
import std.collection.ArrayList

public enum Res<T, E> {
    | Ok(T)
    | Err(E)
}

// ErrCtx：loc/seq 上下文载荷（对齐 ErrCtx struct）
public struct ErrCtx {
    let loc: String
    let seq: Int64
    public init(loc!: String = "unknown", seq!: Int64 = 0) {
        this.loc = loc
        this.seq = seq
    }
    public func locV(): String { loc }
    public func seqV(): Int64 { seq }
}

// 域异常族：DaoError / EqlError（Cangjie 以异常类 + kind 承载 MoonBit suberror）
public class NopError <: Exception {
    let kind: String
    let ctx: ErrCtx
    let params: HashMap<String, String>
    public init(kind: String, msg: String, ctx!: ErrCtx) {
        super(msg)
        this.kind = kind
        this.ctx = ctx
        this.params = HashMap<String, String>()
    }
    public func kindV(): String { kind }
    public func ctxV(): ErrCtx { ctx }
    public func getLoc(): Option<String> {
        if (ctx.locV() == "unknown") { None<String> } else { Some(ctx.locV()) }
    }
    public func getParam(k: String): Option<String> { params.get(k) }
    public func putParam(k: String, v: String): Unit { params.add(k, v) }
}

// get_code：按 kind 前缀映射错误码（§5 桩语义）
public func getCode(e: NopError): Option<String> {
    let k = e.kindV()
    if (k == "nop.dao.PropNotToOneRelation") { Some("nop.dao.prop-not-to-one") }
    else if (k == "nop.eql.InvalidIntervalUnit") { Some("nop.eql.invalid-interval") }
    else { None<String> }
}

// should_rollback：默认 true，标记 param 可覆盖
public func shouldRollback(e: NopError): Bool {
    match (e.getParam("__rollback")) {
        case Some("false") => false
        case _ => true
    }
}

// classify：域前缀分类
public enum ErrorKind {
    | KDao
    | KEql
    | KOther

    public operator func ==(that: ErrorKind): Bool {
        match ((this, that)) {
            case (KDao, KDao) => true
            case (KEql, KEql) => true
            case (KOther, KOther) => true
            case _ => false
        }
    }
}

public func classify(e: NopError): ErrorKind {
    let k = e.kindV()
    if (k.startsWith("nop.dao")) { KDao }
    else if (k.startsWith("nop.eql")) { KEql }
    else { KOther }
}

// 边界降级：域异常 → FailureBean（对齐 Result 边界降级语义）
public struct FailureBean {
    let errorCode: String
    let errorMsg: String
    public init(errorCode: String, errorMsg: String) {
        this.errorCode = errorCode
        this.errorMsg = errorMsg
    }
}

public func failureBean(e: NopError): FailureBean {
    let code = match (getCode(e)) {
        case Some(c) => c
        case None => e.kindV()
    }
    FailureBean(code, e.message)
}

// 解析 prop：to-one 校验（抛 DaoError）
public func checkToOneProp(entity: String, propName: String, loc!: String = "x.cj:1", seq!: Int64 = 1): Unit {
    if (!propName.endsWith("_")) {
        let e = NopError("nop.dao.PropNotToOneRelation",
            "prop ${propName} is not to-one", ctx: ErrCtx(loc: loc, seq: seq))
        e.putParam("entity", entity)
        throw e
    }
}

// 解析 interval：单位校验（抛 EqlError）
public func parseInterval(raw: String, loc!: String = "x.cj:2", seq!: Int64 = 2): Unit {
    var letters = StringBuilder()
    for (c in raw.toRuneArray()) {
        if (c.isAsciiLetter()) { letters.append(c.toString()) }
    }
    let u = letters.toString()
    if (u != "day" && u != "hour" && u != "minute" && u != "second") {
        let e = NopError("nop.eql.InvalidIntervalUnit",
            "bad interval ${raw}", ctx: ErrCtx(loc: loc, seq: seq))
        e.putParam("value", raw)
        throw e
    }
}

// run_pipeline：多步校验，收集首个错误的 FailureBean（Result 边界降级出口）
public func resolveAsResult(propName: String): Res<String, FailureBean> {
    try {
        checkToOneProp("Voucher", propName)
        Ok<String, FailureBean>("ok:${propName}")
    } catch (e: NopError) {
        Err<String, FailureBean>(failureBean(e))
    }
}

// 跨域宽化传播：两域异常统一以 NopError 通道传播后分类
public func parseAll(props: ArrayList<String>, raws: ArrayList<String>): Res<Int64, FailureBean> {
    var n: Int64 = 0
    for (p in props) {
        try {
            checkToOneProp("Voucher", p)
            n = n + 1
        } catch (e: NopError) {
            return Err<Int64, FailureBean>(failureBean(e))
        }
    }
    for (r in raws) {
        try {
            parseInterval(r)
            n = n + 1
        } catch (e: NopError) {
            return Err<Int64, FailureBean>(failureBean(e))
        }
    }
    Ok<Int64, FailureBean>(n)
}
