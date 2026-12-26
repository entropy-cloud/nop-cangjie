// 审计探针 pa5a_unused_var（对齐 nop-moonbit examples/audit_probes/pa5a_unused_var）
package pa5a_unused_var

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 lib.mbt =====
// ///|
// pub fn f() -> Int {
//   let unused = 42
//   1
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。