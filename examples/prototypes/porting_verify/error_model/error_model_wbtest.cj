package error_model

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList

func isDao(e: NopError): Bool { classify(e) == KDao }
func kindOf(e: NopError): ErrorKind { classify(e) }

@Test
func testDaoErrorCarriesCtx() {
    // A-1：域异常携带 loc/seq
    try {
        checkToOneProp("Voucher", "goods", loc: "biz.cj:9", seq: 7)
        @Assert(false)
    } catch (e: NopError) {
        @Assert(kindOf(e) == KDao)
        @Assert(e.kindV() == "nop.dao.PropNotToOneRelation")
        match (e.getLoc()) {
            case Some(loc) => @Assert(loc == "biz.cj:9")
            case None => @Assert(false)
        }
        @Assert(e.ctxV().seqV() == 7)
    }
}

@Test
func testGetParamAndCode() {
    // A-2：参数化载荷 + 错误码映射
    try {
        checkToOneProp("Voucher", "goods")
        @Assert(false)
    } catch (e: NopError) {
        @Assert(match (e.getParam("entity")) {
            case Some(v) => v == "Voucher"
            case None => false
        })
        match (getCode(e)) {
            case Some(c) => @Assert(c == "nop.dao.prop-not-to-one")
            case None => @Assert(false)
        }
    }
}

@Test
func testEqlErrorClassified() {
    // A-3：跨域宽化传播——EqlError 构造值直接分类
    let e = NopError("nop.eql.InvalidIntervalUnit", "bad unit", ctx: ErrCtx())
    @Assert(kindOf(e) == KEql)
    match (getCode(e)) {
        case Some(c) => @Assert(c == "nop.eql.invalid-interval")
        case None => @Assert(false)
    }
}

@Test
func testResultBoundaryDegrade() {
    // A-4：Result 边界降级（域异常 → FailureBean）
    match (resolveAsResult("goods")) {
        case Err(fb) =>
            @Assert(fb.errorCode == "nop.dao.prop-not-to-one")
            @Assert(fb.errorMsg != "")
        case Ok(_) => @Assert(false)
    }
    match (resolveAsResult("goods_")) {
        case Ok(v) => @Assert(v == "ok:goods_")
        case Err(_) => @Assert(false)
    }
}

@Test
func testShouldRollbackDefaultAndOverride() {
    // A-5：回滚语义（默认 true；__rollback=false 覆盖）
    try {
        checkToOneProp("Voucher", "goods")
        @Assert(false)
    } catch (e: NopError) {
        @Assert(shouldRollback(e))
        e.putParam("__rollback", "false")
        @Assert(!shouldRollback(e))
    }
}

@Test
func testWidePropagationPipeline() {
    // 多步校验首错降级
    let props = ArrayList<String>()
    props.add("goods_")
    let raws = ArrayList<String>()
    raws.add("3day")
    raws.add("5fortnight")
    match (parseAll(props, raws)) {
        case Err(fb) => @Assert(fb.errorCode == "nop.eql.invalid-interval")
        case Ok(_) => @Assert(false)
    }
    let okRaws = ArrayList<String>()
    okRaws.add("3hour")
    match (parseAll(props, okRaws)) {
        case Ok(n) => @Assert(n == 2)
        case Err(_) => @Assert(false)
    }
}
