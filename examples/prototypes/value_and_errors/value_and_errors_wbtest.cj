// 黑盒测试：对齐 nop-moonbit value_and_errors 的差分测试子集
package value_and_errors

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList
import std.collection.HashMap

func optIsNone<T>(o: Option<T>): Bool {
    match (o) {
        case None => true
        case Some(_) => false
    }
}

@Test
func testDecParseRoundTrip() {
    // 40 组两位小数往返
    for (i in 0..40) {
        let s = "${i / 10}.${i % 10}${i % 10}"
        match (decParse(s)) {
            case Some(d) =>
                @Assert(decToString(d) == s)
                @Assert(d.scaleValue() == 2)
            case None => @Assert(false)
        }
    }
    @Assert(decToString(decParse("123.45").getOrThrow()) == "123.45")
    @Assert(decToString(decParse("-0.5").getOrThrow()) == "-0.5")
    @Assert(decToString(Dec(1500, 2)) == "15.00")
}

@Test
func testDecArithmetic() {
    let a = decParse("1.50").getOrThrow()
    let b = decParse("2.25").getOrThrow()
    @Assert(decToString(decAdd(a, b)) == "3.75")
    @Assert(decToString(decSub(b, a)) == "0.75")
    @Assert(decToString(decMul(a, b)) == "3.3750")
    let c = decParse("1").getOrThrow()
    @Assert(decToString(decAdd(a, c)) == "2.50")
    @Assert(decCompare(decParse("1.0").getOrThrow(), decParse("1.00").getOrThrow()) == 0)
}

@Test
func testDivHalfUpHalfEven() {
    let ten = decParse("10").getOrThrow()
    let three = decParse("3").getOrThrow()
    @Assert(decToString(decDiv(ten, three, scale: 4)) == "3.3333")
    let one = decParse("1").getOrThrow()
    let eight = decParse("8").getOrThrow()
    // 0.125：HALF_UP → 0.13，HALF_EVEN → 0.12
    @Assert(decToString(decDiv(one, eight, scale: 2)) == "0.13")
    @Assert(decToString(decDivHalfEven(one, eight, scale: 2)) == "0.12")
    // 2.5 → scale 0：HALF_UP → 3，HALF_EVEN → 2
    @Assert(decToString(decDiv(decParse("5").getOrThrow(), decParse("2").getOrThrow(), scale: 0)) == "3")
    @Assert(decToString(decDivHalfEven(decParse("5").getOrThrow(), decParse("2").getOrThrow(), scale: 0)) == "2")
    // 负数对称
    let negOne = decParse("-1").getOrThrow()
    @Assert(decToString(decDiv(negOne, eight, scale: 2)) == "-0.13")
    @Assert(decToString(decDivHalfEven(negOne, eight, scale: 2)) == "-0.12")
}

@Test
func testPromoteGrid() {
    // 9 个代表性值覆盖全部 7 个 Value 变体
    let grid = ArrayList<Value>([
        VNull, VBool(true), VInt(2), VInt(7),
        VDec(decParse("1.5").getOrThrow()), VDec(decParse("0.5").getOrThrow()),
        VStr("x"), VList(ArrayList<Value>()), VMap(HashMap<String, Value>())
    ])
    for (i in 0..grid.size) {
        for (j in 0..grid.size) {
            let expected = match ((numKind(grid[i]), numKind(grid[j]))) {
                case (Some(KInt), Some(KInt)) => true
                case (Some(_), Some(_)) => true
                case _ => false
            }
            let actual = match (promote(grid[i], grid[j])) {
                case Some(_) => true
                case None => false
            }
            @Assert(actual == expected)
        }
    }
    match (valueAdd(VInt(2), VInt(3))) {
        case Some(VInt(n)) => @Assert(n == 5)
        case _ => @Assert(false)
    }
    match (valueAdd(VInt(2), VDec(decParse("0.5").getOrThrow()))) {
        case Some(VDec(d)) => @Assert(decToString(d) == "2.5")
        case _ => @Assert(false)
    }
}

@Test
func testNonNumericEscape() {
    @Assert(optIsNone(promote(VStr("x"), VInt(1))))
    @Assert(optIsNone(valueAdd(VStr("x"), VInt(1))))
    @Assert(optIsNone(valueCompare(VBool(true), VInt(1))))
    @Assert(optIsNone(toDec(VStr("1.0"))))
    // 逃逸口为显式 None，而非静默 NaN
    @Assert(valueEq(VStr("1"), VInt(1)) == false)
}

@Test
func testEqualsWithScaleTrap() {
    let a: Value = VDec(decParse("1.0").getOrThrow())
    let b: Value = VDec(decParse("1.00").getOrThrow())
    // 结构化相等：scale 参与，判定不等（逐字段比较 Dec）
    match ((a, b)) {
        case (VDec(x), VDec(y)) => @Assert(x.scaleValue() != y.scaleValue())
        case _ => @Assert(false)
    }
    // 数值感知相等：scale 不敏感
    @Assert(valueEq(a, b))
    @Assert(valueEq(VInt(1), a))
    @Assert(!valueEq(VStr("1"), a))
}

@Test
func testJsonRoundTrip() {
    let m = HashMap<String, Value>()
    m["price"] = VDec(decParse("100.50").getOrThrow())
    m["qty"] = VInt(3)
    let text = toJson(VMap(m))
    @Assert(text == "{\"price\":100.50,\"qty\":3}")
    @Assert(jsonRoundTrip(text) == text)
    let lst: Value = VList(ArrayList<Value>([VNull, VBool(true), VStr("x"), VInt(42)]))
    @Assert(jsonRoundTrip(toJson(lst)) == "[null,true,\"x\",42]")
}

@Test
func testBigIntPtrRepr() {
    // 2^53 + 1：repr 保证 JSON 数字文本不走 Float64 精度
    let big: Value = VInt(9007199254740993)
    let text = toJson(big)
    @Assert(text == "9007199254740993")
    @Assert(jsonRoundTrip(text) == text)
    let d: Value = VDec(Dec(100, 2))
    @Assert(toJson(d) == "1.00")
}

@Test
func testErrorModel() {
    try {
        checkToOneProp(loc: "demo.cj:1", seq: 1, entityName: "Voucher", propName: "goods")
        @Assert(false)
    } catch (e: NopException) {
        @Assert(e.kindName() == "nop.dao.PropNotToOneRelation")
        @Assert(match (classify(e)) { case KDao => true case _ => false })
        @Assert(match (e.getParam("propName")) { case Some(VStr(v)) => v == "goods" case _ => false })
        let fb = failureBean(e)
        @Assert(fb.errorCode == "nop.dao.PropNotToOneRelation")
    }
    // to-one 合法
    checkToOneProp(loc: "demo.cj:1", seq: 1, entityName: "Voucher", propName: "goods_")
    try {
        parseInterval(loc: "x.cj:2", seq: 3, raw: "3fortnight")
        @Assert(false)
    } catch (e: NopException) {
        @Assert(match (classify(e)) { case KEql => true case _ => false })
    }
    // Result 双轨
    match (resolvePropAsResult(entityName: "Voucher", propName: "goods")) {
        case Ok(_) => @Assert(false)
        case Err(fb) => @Assert(fb.errorCode == "nop.dao.PropNotToOneRelation")
    }
    match (resolvePropAsResult(entityName: "Voucher", propName: "goods_")) {
        case Ok(v) => @Assert(v == "resolved:Voucher.goods_")
        case Err(_) => @Assert(false)
    }
}
