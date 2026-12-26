// 审计探针 pb4c_readonly_construct（对齐 nop-moonbit examples/audit_probes/pb4c_readonly_construct）
package pb4c_readonly_construct

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 consumer.mbt =====
// ///|
// pub fn construct_readonly() -> @surface.Narrow {
//   { a: 1 }
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。