// 审计探针 pc2b_xlang_enum_corrected（对齐 nop-moonbit examples/audit_probes/pc2b_xlang_enum_corrected）
package pc2b_xlang_enum_corrected

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 lib.mbt =====
// #derive(Debug)
// pub(all) enum Value {
//   VInt(Int)
// }
// 
// ///|
// #derive(Debug)
// pub(all) struct Ident {
//   name : String
// }
// 
// ///|
// #derive(Debug)
// pub(all) enum BinaryOp {
//   Add
//   Sub
// }
// 
// #derive(Debug)
// pub(all) enum Expr {
//   Literal(Value)
//   Identifier(Ident)
//   Binary(op~ : BinaryOp, left~ : Expr, right~ : Expr)
//   Call(callee~ : Expr, args~ : Array[Expr])
//   If(cond~ : Expr, then_~ : Expr, else_~ : Expr?)
// }
// 
// ///|
// pub fn left(e : Expr) -> Expr {
//   match e {
//     Binary(left~, ..) => left
//     _ => Literal(VInt(0))
//   }
// }
// 
// ///|
// test "corrected enum builds, constructs and pattern-matches" {
//   let e = Expr::Binary(op=Add, left=Literal(VInt(1)), right=Literal(VInt(2)))
//   assert_true(left(e) is Literal(VInt(1)))
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。