/// docmeta fixtures — core declarations（all Decl kinds + traps）。
/// Cangjie 语法移植（对齐 nop-moonbit doc_meta/fixtures/sample_core.mbt）。
/// 本目录无 cjpm.toml：cjpm 忽略（不编译），仅作词法/AST fixtures。
/// Core threshold evaluation.
///
/// @param metric 指标名，不可为空
/// @throws EInvalidMetric metric 为空串时抛出
// @custom.feature(id="core-threshold", owner="iot", since="2026Q1")
public func evalThreshold(metric: String, score: Int64): Bool {
    let tricky = "string with // fake comment and ( fake parens )"
    /* nested /* block */ comment inside body */
    metric != "" && score > 0
}

/// Four slashes below is a plain comment, not doc.
//// this line is NOT a doc comment
public struct Point {
    let x: Int64
    let y: Int64
}

/// Color variants.
public enum Color {
    | Red
    | Green(Int64)
    | Blue(String, Bool)
}

/// Big error surface（Cangjie 以异常类族承载 MoonBit error/suberror）。
public class BigErr <: Exception {
    public init(msg: String) { super(msg) }
}

/// Small error surface.
public class SmallErr <: Exception {
    public init() { super("small") }
}

/// Greeter contract.
public interface Greeter {
    func greet(name: String): String
}

/// Type forms：Cangjie 无独立 type alias 三形态，以 struct/interface/let 投影。
public struct Wrapped {
    let value: Int64
}

public struct AliasPoint {
    let x: Int64
    let y: Int64
}

let counter = 1

public const MAX: Int64 = 10
