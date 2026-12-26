package serialization

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList

@Test
func testIntRoundTrip() {
    // 2^53+1 整值保真（INV-S1）
    @Assert(encode(VInt(9007199254740993)) == "9007199254740993")
    @Assert(match (decode("9007199254740993")) { case VInt(n) => n == 9007199254740993 case _ => false })
    @Assert(encode(decode("9007199254740993")) == "9007199254740993")
}

@Test
func testNonIntegerDowngrade() {
    // 非整值显式降级为字符串
    @Assert(match (encodeDowngrade(3.5)) { case VStr(s) => s.startsWith("3.5") case _ => false })
    @Assert(match (encodeDowngrade(4.0)) { case VInt(n) => n == 4 case _ => false })
    @Assert(encode(VStr("3.500000")) == "\"3.500000\"")
}

@Test
func testNestedRoundTrip() {
    let inner = ArrayList<(String, V)>()
    inner.add(("price", VInt(100)))
    inner.add(("ok", VBool(true)))
    let outer = ArrayList<(String, V)>()
    outer.add(("data", VObj(inner)))
    let tags = ArrayList<V>()
    tags.add(VStr("a"))
    tags.add(VNull)
    outer.add(("tags", VList(tags)))
    let v = VObj(outer)
    let text = encode(v)
    @Assert(text == "{\"data\":{\"price\":100,\"ok\":true},\"tags\":[\"a\",null]}")
    @Assert(encode(decode(text)) == text)
}

@Test
func testNormalizePath() {
    @Assert(normalizePath("/a/./b/../c") == "/a/c")
    @Assert(normalizePath("/") == "/")
    @Assert(normalizePath("/x/y/../z/./w") == "/x/z/w")
    @Assert(normalizePath("/a/../../b") == "/b")
}

@Test
func testVfsTenantPrefix() {
    let v = MemVfs(tenant: "t1")
    v.write("/conf/app.cj", "data")
    match (v.read("/conf/app.cj")) {
        case Some(d) => @Assert(d == "data")
        case None => @Assert(false)
    }
    // 键带租户前缀
    @Assert(v.keys()[0] == "/tenants/t1/conf/app.cj")
    // 无租户
    let v2 = MemVfs()
    v2.write("/a.txt", "x")
    @Assert(v2.keys()[0] == "/a.txt")
}
