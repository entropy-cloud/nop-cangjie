// enum_vm 差分测试子集（对齐 nop-moonbit enum_vm/vectors.mbt + contract.mbt）
package enum_vm

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList

func envOf(entries: ArrayList<(String, Value)>): Env {
    Env.fromArray(entries)
}

func numExpr(n: Float64): Expr { ENum(n) }

@Test
func testTreeVsVmLiterals() {
    let env = Env()
    let vectors = ArrayList<Expr>()
    vectors.add(ENum(42.0))
    vectors.add(EStr("hi"))
    vectors.add(EBool(true))
    vectors.add(ENull)
    vectors.add(EUndefLit)
    for (v in vectors) {
        match (runPair(v, env)) {
            case POk(a, b) =>
                @Assert(match ((a, b)) {
                    case (VNull, VNull) => true
                    case (VUndef, VUndef) => true
                    case (VBool(x), VBool(y)) => x == y
                    case (VStr(x), VStr(y)) => x == y
                    case (VNum(x), VNum(y)) => x == y
                    case _ => false
                })
            case PErr(_, _) => @Assert(false)
        }
    }
}

@Test
func testBinArithAndDivByZero() {
    let env = Env()
    match (runPair(EBin("/", ENum(1.0), ENum(0.0)), env)) {
        case POk(VNum(a), VNum(b)) =>
            @Assert(a.isInf())
            @Assert(b.isInf())
        case _ => @Assert(false)
    }
    match (runPair(EBin("+", ENum(2.0), ENum(3.0)), env)) {
        case POk(VNum(a), VNum(b)) => @Assert(a == 5.0 && b == 5.0)
        case _ => @Assert(false)
    }
    // JS `+` 拼接
    match (runPair(EBin("+", EStr("a"), ENum(1.0)), env)) {
        case POk(VStr(a), VStr(b)) => @Assert(a == "a1" && b == "a1")
        case _ => @Assert(false)
    }
}

@Test
func testEqualitySemantics() {
    let env = Env()
    // null/undefined 互等
    match (runPair(EBin("==", ENull, EUndefLit), env)) {
        case POk(VBool(a), VBool(b)) => @Assert(a && b)
        case _ => @Assert(false)
    }
    // 跨类型 false
    match (runPair(EBin("==", ENum(1.0), EStr("1")), env)) {
        case POk(VBool(a), VBool(b)) => @Assert(!a && !b)
        case _ => @Assert(false)
    }
}

@Test
func testShortCircuitAndCoalesce() {
    let env = Env()
    // && 短路：左假返回左值（不抛未定义变量错误）
    match (runPair(ELog("&&", EBool(false), EVar("missing")), env)) {
        case POk(VBool(a), VBool(b)) => @Assert(!a && !b)
        case _ => @Assert(false)
    }
    // || 短路：左真返回左值
    match (runPair(ELog("||", EBool(true), EVar("missing")), env)) {
        case POk(VBool(a), VBool(b)) => @Assert(a && b)
        case _ => @Assert(false)
    }
    // ?? 穿透：nullish 取右侧
    match (runPair(ECoalesce(ENull, ENum(7.0)), env)) {
        case POk(VNum(a), VNum(b)) => @Assert(a == 7.0 && b == 7.0)
        case _ => @Assert(false)
    }
}

@Test
func testUndefinedVarFailLoud() {
    let env = Env()
    match (runPair(EVar("nope"), env)) {
        case PErr(EUndefinedVar("nope"), EUndefinedVar("nope")) => @Assert(true)
        case _ => @Assert(false)
    }
}

@Test
func testTernaryAndMember() {
    let entries = ArrayList<(String, Value)>()
    let obj = ArrayList<(String, Value)>()
    obj.add(("amount", VNum(10.0)))
    entries.add(("obj", VObj(obj)))
    entries.add(("flag", VBool(true)))
    let env = envOf(entries)
    // 三元
    match (runPair(ETernary(EVar("flag"), ENum(1.0), ENum(2.0)), env)) {
        case POk(VNum(a), VNum(b)) => @Assert(a == 1.0 && b == 1.0)
        case _ => @Assert(false)
    }
    // 成员访问
    match (runPair(EMember(EVar("obj"), "amount", false), env)) {
        case POk(VNum(a), VNum(b)) => @Assert(a == 10.0 && b == 10.0)
        case _ => @Assert(false)
    }
    // 非 optional 链 null 访问 → EUnpopulatedAccess
    match (runPair(EMember(EVar("obj"), "nope", false), env)) {
        case POk(VUndef, VUndef) => @Assert(true) // VObj 缺属性 → VUndef
        case _ => @Assert(false)
    }
}

@Test
func testBuiltinSumLen() {
    let env = Env()
    let items = ArrayList<Value>()
    items.add(VNum(1.0))
    items.add(VNum(2.0))
    items.add(VNum(3.5))
    let args = ArrayList<Expr>()
    args.add(EVar("xs"))
    let entries = ArrayList<(String, Value)>()
    entries.add(("xs", VList(items)))
    let env2 = envOf(entries)
    // 树遍历用 env2（xs 已定义）
    match (runPair(ECall("SUM", args), env2)) {
        case POk(VNum(a), VNum(b)) => @Assert(a == 6.5 && b == 6.5)
        case _ => @Assert(false)
    }
    let args2 = ArrayList<Expr>()
    args2.add(EStr("abc"))
    match (runPair(ECall("LEN", args2), env)) {
        case POk(VNum(a), VNum(b)) => @Assert(a == 3.0 && b == 3.0)
        case _ => @Assert(false)
    }
    // 未知内置 → EBadCallTarget
    match (runPair(ECall("FOO", ArrayList<Expr>()), env)) {
        case PErr(EBadCallTarget("FOO"), EBadCallTarget("FOO")) => @Assert(true)
        case _ => @Assert(false)
    }
}

@Test
func testDeepNesting() {
    // deep_ternary / deep_concat 深嵌套编译期栈安全
    let env = Env()
    func deepTernary(n: Int64): Expr {
        var e: Expr = ENum(0.0)
        for (_i in 0..n) {
            e = ETernary(EBool(true), ENum(1.0), e)
        }
        e
    }
    match (runPair(deepTernary(50), env)) {
        case POk(VNum(a), VNum(b)) => @Assert(a == 1.0 && b == 1.0)
        case _ => @Assert(false)
    }
}

@Test
func testDiffVectorsOkAndErr() {
    // diff_env / diff_vectors_ok / diff_vectors_err 的最小投影
    let env = Env()
    let okVectors = ArrayList<Expr>()
    okVectors.add(EBin("==", ENum(1.0), ENum(1.0)))
    okVectors.add(ELog("&&", EBool(true), EStr("x")))
    okVectors.add(ECoalesce(EUndefLit, EStr("d")))
    for (v in okVectors) {
        match (runPair(v, env)) {
            case POk(_, _) => @Assert(true)
            case PErr(_, _) => @Assert(false)
        }
    }
    let errVectors = ArrayList<Expr>()
    errVectors.add(EVar("ghost"))
    for (v in errVectors) {
        match (runPair(v, env)) {
            case PErr(_, _) => @Assert(true)
            case POk(_, _) => @Assert(false)
        }
    }
}
