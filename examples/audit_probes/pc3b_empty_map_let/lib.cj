// 审计探针 pc3b_empty_map_let（对齐 nop-moonbit examples/audit_probes/pc3b_empty_map_let）
package pc3b_empty_map_let

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 lib.mbt =====
// ///|
// fn take(m : Map[String, Int]) -> Int {
//   match m.get("a") {
//     Some(v) => v
//     None => 0
//   }
// }
// 
// ///|
// pub fn let_position() -> Int {
//   let m : Map[String, Int] = {}
//   take(m)
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。