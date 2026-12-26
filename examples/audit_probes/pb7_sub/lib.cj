// 审计探针 pb7_sub（对齐 nop-moonbit examples/audit_probes/pb7_sub）
package pb7_sub

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 sub.mbt =====
// ///|
// pub fn hi() -> Int {
//   1
// }
// 
// ///|
// pub(open) trait Greets {
//   greet(Self) -> String
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。