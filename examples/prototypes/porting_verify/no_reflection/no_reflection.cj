// porting_verify/no_reflection：trait BeanOps + 编译期 meta 表 + BeanRegistry（无反射）
package no_reflection

import std.collection.ArrayList
import std.convert.*
import std.collection.HashMap

// BeanOps：编译期属性访问协议（替代反射的静态 meta 面）
public interface BeanOps {
    func propNames(): ArrayList<String>
    func getProp(b: Any, name: String): Option<String>
    func setProp(b: Any, name: String, v: String): Bool
}

// Voucher：示例实体（无反射：属性访问经编译期分派）
public class Voucher {
    public var no: String
    public var amount: Int64
    public init(no: String, amount: Int64) {
        this.no = no
        this.amount = amount
    }
}

public class VoucherOps <: BeanOps {
    public init() {}
    public func propNames(): ArrayList<String> {
        let xs = ArrayList<String>()
        xs.add("no")
        xs.add("amount")
        xs
    }
    public func getProp(b: Any, name: String): Option<String> {
        match (b) {
            case v: Voucher =>
                if (name == "no") { Some(v.no) }
                else if (name == "amount") { Some("${v.amount}") }
                else { None<String> }
            case _ => None<String>
        }
    }
    public func setProp(b: Any, name: String, v: String): Bool {
        match (b) {
            case vo: Voucher =>
                if (name == "no") { vo.no = v; true }
                else if (name == "amount") {
                    match (Int64.tryParse(v)) {
                        case Some(n) => vo.amount = n; true
                        case None => false
                    }
                } else { false }
            case _ => false
        }
    }
}

// BeanRegistry：类型名 → ops 注册表（编译期装配，运行期查表）
public class BeanRegistry {
    let ops: HashMap<String, BeanOps>
    let types: HashMap<String, ArrayList<String>>
    public init() {
        ops = HashMap<String, BeanOps>()
        types = HashMap<String, ArrayList<String>>()
    }
    public func register(typeName: String, o: BeanOps): Unit {
        ops.add(typeName, o)
        types.add(typeName, o.propNames())
    }
    public func lookup(typeName: String): Option<BeanOps> { ops.get(typeName) }
    public func propMeta(typeName: String): Option<ArrayList<String>> { types.get(typeName) }
    public func findByPropName(propName: String): ArrayList<String> {
        let hits = ArrayList<String>()
        let ks = ArrayList<String>()
        for (k in types.keys()) { ks.add(k) }
        for (k in ks) {
            match (types.get(k)) {
                case Some(props) =>
                    for (p in props) {
                        if (p == propName) { hits.add(k) }
                    }
                case None => ()
            }
        }
        hits
    }
}

public enum Res<T, E> {
    | Ok(T)
    | Err(E)
}

public enum BeanError {
    | UnknownProp(String)
    | UnknownType(String)
    public func describe(): String {
        match (this) {
            case UnknownProp(p) => "UnknownProp(${p})"
            case UnknownType(t) => "UnknownType(${t})"
        }
    }
}

// 无反射属性写回入口
public func writeProp(reg: BeanRegistry, typeName: String, b: Any,
                      name: String, v: String): Res<Unit, BeanError> {
    match (reg.lookup(typeName)) {
        case Some(o) =>
            if (o.setProp(b, name, v)) {
                Ok<Unit, BeanError>(())
            } else {
                Err<Unit, BeanError>(BeanError.UnknownProp(name))
            }
        case None => Err<Unit, BeanError>(BeanError.UnknownType(typeName))
    }
}
