// 审计探针 pb4_mbti_surface（对齐 nop-moonbit examples/audit_probes/pb4_mbti_surface）
package pb4_mbti_surface

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 surface.mbt =====
// ///|
// pub(all) struct Wide {
//   x : Int
//   mut y : Int
// }
// 
// ///|
// pub struct Narrow {
//   a : Int
// }
// 
// ///|
// pub(all) enum Kind {
//   A(label~ : Int)
//   B
// }
// 
// ///|
// pub trait Named {
//   name(Self) -> String
// }
// 
// #derive(Debug, Eq)
// pub(all) suberror LoadError {
//   Missing(key~ : String)
// }
// 
// ///|
// pub fn Wide::read(self : Wide, key : String) -> Int raise LoadError {
//   match key {
//     "x" => self.x
//     "y" => self.y
//     _ => raise LoadError::Missing(key=key)
//   }
// }
// 
// ///|
// fn helper() -> Int {
//   0
// }
// 
// ///|
// pub fn make() -> Wide {
//   { x: 1, y: 2 }
// }
// 
// ///|
// pub fn make_narrow() -> Narrow {
//   { a: 1 }
// }
// 
// ///|
// pub fn peek() -> Int {
//   helper()
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。