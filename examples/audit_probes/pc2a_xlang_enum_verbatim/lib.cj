// 审计探针 pc2a_xlang_enum_verbatim（对齐 nop-moonbit examples/audit_probes/pc2a_xlang_enum_verbatim）
package pc2a_xlang_enum_verbatim

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 lib.mbt =====
// ///|
// pub(all) enum Value {
//   VInt(Int)
// }
// 
// ///|
// pub(all) struct Ident {
//   name : String
// }
// 
// ///|
// pub(all) enum BinaryOp {
//   Add
//   Sub
// }
// 
// ///|
// pub(all) enum Expr {
//   Literal(Value)
//   Identifier(Ident)
//   Binary(op : BinaryOp, left : Expr, right : Expr)
//   Call(callee : Expr, args : Array[Expr])
//   If(cond : Expr, then_ : Expr, else_ : Expr?)
// } derive(Debug)
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。