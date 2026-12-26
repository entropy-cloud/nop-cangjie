package no_reflection

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList

func reg(): BeanRegistry {
    let r = BeanRegistry()
    r.register("Voucher", VoucherOps())
    r
}

@Test
func testPropMetaFromCompileTimeTable() {
    let r = reg()
    match (r.propMeta("Voucher")) {
        case Some(props) =>
            @Assert(props.size == 2)
            @Assert(props[0] == "no")
            @Assert(props[1] == "amount")
        case None => @Assert(false)
    }
}

@Test
func testPropRead() {
    let r = reg()
    let v = Voucher("V-1", 42)
    match (r.lookup("Voucher")) {
        case Some(o) =>
            @Assert(match (o.getProp(v, "no")) {
                case Some(s) => s == "V-1"
                case None => false
            })
            @Assert(match (o.getProp(v, "amount")) {
                case Some(s) => s == "42"
                case None => false
            })
            @Assert(o.getProp(v, "ghost").isNone())
        case None => @Assert(false)
    }
}

@Test
func testPropWriteBack() {
    let r = reg()
    let v = Voucher("V-1", 42)
    match (writeProp(r, "Voucher", v, "no", "V-2")) {
        case Ok(_) => @Assert(v.no == "V-2")
        case Err(e) => @Assert(false)
    }
    match (writeProp(r, "Voucher", v, "amount", "99")) {
        case Ok(_) => @Assert(v.amount == 99)
        case Err(_) => @Assert(false)
    }
}

@Test
func testUnknownPropFailsLoud() {
    let r = reg()
    let v = Voucher("V-1", 1)
    @Assert(match (writeProp(r, "Voucher", v, "ghost", "x")) {
        case Err(UnknownProp("ghost")) => true
        case _ => false
    })
}

@Test
func testUnknownTypeFailClosed() {
    let r = reg()
    @Assert(match (writeProp(r, "Ghost", Voucher("a", 1), "no", "x")) {
        case Err(UnknownType("Ghost")) => true
        case _ => false
    })
}

@Test
func testFindByPropName() {
    let r = reg()
    let hits = r.findByPropName("amount")
    @Assert(hits.size == 1)
    @Assert(hits[0] == "Voucher")
    @Assert(r.findByPropName("nope").size == 0)
}
