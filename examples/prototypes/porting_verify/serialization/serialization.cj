// porting_verify/serialization：Value↔JSON 双向编解码（整值保真/非整值降级）、
// 路径归一化、内存 VFS、租户前缀。对齐 nop-moonbit porting_verify/serialization。
package serialization

import std.collection.ArrayList
import std.convert.*
import std.collection.HashMap

public enum V {
    | VNull
    | VBool(Bool)
    | VInt(Int64)
    | VStr(String)
    | VList(ArrayList<V>)
    | VObj(ArrayList<(String, V)>)
}

// encode：整值数字直接文本输出（保真）；非整值显式降级为 VStr（INV-S1 面）
public func encode(v: V): String {
    match (v) {
        case VNull => "null"
        case VBool(b) => if (b) { "true" } else { "false" }
        case VInt(i) => "${i}"
        case VStr(s) => jsonQuoteStr(s)
        case VList(xs) =>
            let parts = ArrayList<String>()
            for (x in xs) { parts.add(encode(x)) }
            "[" + join(parts, ",") + "]"
        case VObj(entries) =>
            let parts = ArrayList<String>()
            for ((k, x) in entries) {
                parts.add(jsonQuoteStr(k) + ":" + encode(x))
            }
            "{" + join(parts, ",") + "}"
    }
}

// encodeDowngrade：非整值 Float64 → VStr 显式降级（避免精度损失）
public func encodeDowngrade(n: Float64): V {
    if (n == Float64(Int64(n)) && !n.isNaN() && !n.isInf()) {
        VInt(Int64(n))
    } else {
        VStr("${n}")
    }
}

func jsonQuoteStr(s: String): String {
    let sb = StringBuilder()
    sb.append("\"")
    for (c in s.toRuneArray()) {
        if (c == r'"') { sb.append("\\\"") } else { sb.append(c.toString()) }
    }
    sb.append("\"")
    sb.toString()
}

func join(xs: ArrayList<String>, sep: String): String {
    let sb = StringBuilder()
    for (i in 0..xs.size) {
        if (i > 0) { sb.append(sep) }
        sb.append(xs[i])
    }
    sb.toString()
}

// decode：最小 JSON 解析（数字仅整值；小数/指数 → VStr 降级）
public func decode(text: String): V {
    let cs = text.toRuneArray()
    var i: Int64 = 0
    func skipWs(): Unit {
        while (i < cs.size && (cs[i] == r' ' || cs[i] == r'\n' || cs[i] == r'\t')) { i = i + 1 }
    }
    func parseStr(): String {
        i = i + 1
        let sb = StringBuilder()
        while (i < cs.size) {
            let c = cs[i]
            if (c == r'"') { i = i + 1; return sb.toString() }
            sb.append(c.toString())
            i = i + 1
        }
        sb.toString()
    }
    func parseV(): V {
        skipWs()
        let c = cs[i]
        if (c == r'{') {
            i = i + 1
            let entries = ArrayList<(String, V)>()
            skipWs()
            if (cs[i] == r'}') { i = i + 1; return VObj(entries) }
            while (true) {
                skipWs()
                let k = parseStr()
                skipWs()
                i = i + 1
                let v = parseV()
                entries.add((k, v))
                skipWs()
                if (i < cs.size && cs[i] == r',') { i = i + 1 } else { i = i + 1; break }
            }
            return VObj(entries)
        }
        if (c == r'[') {
            i = i + 1
            let xs = ArrayList<V>()
            skipWs()
            if (cs[i] == r']') { i = i + 1; return VList(xs) }
            while (true) {
                xs.add(parseV())
                skipWs()
                if (i < cs.size && cs[i] == r',') { i = i + 1 } else { i = i + 1; break }
            }
            return VList(xs)
        }
        if (c == r'"') { return VStr(parseStr()) }
        if (c == r't') { i = i + 4; return VBool(true) }
        if (c == r'f') { i = i + 5; return VBool(false) }
        if (c == r'n') { i = i + 4; return VNull }
        // 数字
        let start = i
        var isInt = true
        while (i < cs.size) {
            let d = cs[i]
            if (d.isAsciiNumber() || d == r'-') { i = i + 1 }
            else { isInt = false; break }
        }
        let text2 = text[start..i]
        match (Int64.tryParse(text2)) {
            case Some(n) => return VInt(n)
            case None => return VStr(text2)
        }
    }
    parseV()
}

// ===== 路径归一化（/a/./b/../c → /a/c） =====

public func normalizePath(p: String): String {
    let parts = ArrayList<String>()
    let cur = StringBuilder()
    for (c in p.toRuneArray()) {
        if (c == r'/') {
            flushSeg(parts, cur)
        } else {
            cur.append(c.toString())
        }
    }
    flushSeg(parts, cur)
    let sb = StringBuilder()
    for (seg in parts) {
        sb.append("/")
        sb.append(seg)
    }
    if (parts.size == 0) { return "/" }
    sb.toString()
}

func flushSeg(parts: ArrayList<String>, cur: StringBuilder): Unit {
    let seg = cur.toString()
    cur.reset()
    if (seg == "" || seg == ".") { return }
    if (seg == "..") {
        if (parts.size > 0) { parts.remove(at: parts.size - 1) }
        return
    }
    parts.add(seg)
}

// ===== 内存 VFS + 租户前缀 =====

public class MemVfs {
    let files: HashMap<String, String>
    let tenant: String
    public init(tenant!: String = "") {
        files = HashMap<String, String>()
        this.tenant = tenant
    }
    public func resolve(path: String): String {
        let norm = normalizePath(path)
        if (tenant == "") { return norm }
        "/tenants/${tenant}${norm}"
    }
    public func write(path: String, data: String): Unit {
        files.add(resolve(path), data)
    }
    public func read(path: String): Option<String> {
        files.get(resolve(path))
    }
    public func keys(): ArrayList<String> {
        let ks = ArrayList<String>()
        for (k in files.keys()) { ks.add(k) }
        ks
    }
}
