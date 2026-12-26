// 审计探针 pa5c_ambiguous_braces（对齐 nop-moonbit examples/audit_probes/pa5c_ambiguous_braces）
package pa5c_ambiguous_braces

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 lib.mbt =====
// ///|
// pub fn empty_map_via_braces() -> Map[String, Int] {
//   let m : Map[String, Int] = {}
//   m
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。