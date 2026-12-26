// eql_subset 差分测试子集（对齐 nop-moonbit eql_subset/contract.mbt）
package eql_subset

import value_and_errors.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList

@Test
func testLexBasic() {
    let errs = ArrayList<ParseError>()
    let toks = lex("SELECT id, name FROM Voucher WHERE amount >= 100", errs)
    @Assert(errs.size == 0)
    @Assert(toks[0].textV() == "SELECT")
    @Assert(toks[2].kindV() == TComma)
    @Assert(toks[toks.size - 1].textV() == "100")
}

@Test
func testLexErrorTolerance() {
    let errs = ArrayList<ParseError>()
    let toks = lex("SELECT a FROM b WHERE x = 'unterminated", errs)
    @Assert(errs.size == 1) // 未闭合字符串
    @Assert(toks.size > 0) // 尽力扫描
    // 非法字符
    let errs2 = ArrayList<ParseError>()
    let _ = lex("SELECT @ FROM t", errs2)
    @Assert(errs2.size == 1)
}

@Test
func testParseAndGenSimple() {
    let out = parse("SELECT id, name FROM Voucher")
    @Assert(!out.hasErrors())
    match (out.ast) {
        case Some(s) =>
            @Assert(s.entityV() == "Voucher")
            @Assert(s.fieldsV().size == 2)
            let desc = genSql(s, Dialect.DPostgres)
            @Assert(desc.sqlText() == "SELECT id, name FROM Voucher")
            @Assert(desc.paramValues().size == 0)
        case None => @Assert(false)
    }
}

@Test
func testParseWhereCompare() {
    let out = parse("SELECT id FROM Voucher WHERE amount >= 100 AND status = 'POSTED'")
    @Assert(!out.hasErrors())
    match (out.ast) {
        case Some(s) =>
            let desc = genSql(s, Dialect.DPostgres)
            @Assert(desc.sqlText() == "SELECT id FROM Voucher WHERE (amount >= $1 AND status = $2)")
            @Assert(desc.paramValues().size == 2)
            @Assert(match (desc.paramValues()[0]) { case VInt(n) => n == 100 case _ => false })
            @Assert(match (desc.paramValues()[1]) { case VStr(s) => s == "POSTED" case _ => false })
        case None => @Assert(false)
    }
}

@Test
func testParseWhereOrAndIn() {
    let out = parse("SELECT id FROM Voucher WHERE status = 'A' OR status = 'B' OR id IN (1, 2, 3)")
    @Assert(!out.hasErrors())
    match (out.ast) {
        case Some(s) =>
            let desc = genSql(s, Dialect.DPostgres)
            @Assert(desc.sqlText().contains("IN ($3,$4,$5)"))
            @Assert(desc.paramValues().size == 5)
        case None => @Assert(false)
    }
}

@Test
func testParseIsNullLike() {
    let out = parse("SELECT id FROM Voucher WHERE remark IS NULL AND name LIKE '%x%'")
    @Assert(!out.hasErrors())
    match (out.ast) {
        case Some(s) =>
            let desc = genSql(s, Dialect.DPostgres)
            @Assert(desc.sqlText().contains("IS NULL"))
            @Assert(desc.sqlText().contains("LIKE $1"))
        case None => @Assert(false)
    }
}

@Test
func testParseNestedParens() {
    let out = parse("SELECT id FROM Voucher WHERE (a = 1 OR b = 2) AND c = 3")
    @Assert(!out.hasErrors())
    match (out.ast) {
        case Some(s) =>
            let desc = genSql(s, Dialect.DPostgres)
            @Assert(desc.sqlText().contains("(a = $1 OR b = $2)"))
        case None => @Assert(false)
    }
}

@Test
func testParseErrorsCollected() {
    let out = parse("UPDATE t SET x = 1")
    @Assert(out.hasErrors()) // 不支持 UPDATE
    @Assert(out.ast.isNone())
    let out2 = parse("SELECT FROM t")
    @Assert(out2.hasErrors()) // 缺字段
}

@Test
func testWithTxCommitAndRollback() {
    let d = Driver()
    withTx(d, { =>
        let _ = d.query("SELECT 1")
    })
    @Assert(d.committed == 1)
    @Assert(d.rolledBack == 0)
    @Assert(!d.inTx)
    // body 抛异常 → 回滚并重抛
    var caught = false
    try {
        withTx(d, { =>
            throw NopException("nop.eql.ForceRollback", "boom")
        })
    } catch (e: NopException) {
        caught = true
    }
    @Assert(caught)
    @Assert(d.committed == 1)
    @Assert(d.rolledBack == 1)
    @Assert(!d.inTx)
}
