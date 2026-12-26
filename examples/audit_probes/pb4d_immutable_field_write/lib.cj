// 审计探针 pb4d_immutable_field_write（对齐 nop-moonbit examples/audit_probes/pb4d_immutable_field_write）
package pb4d_immutable_field_write

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 consumer.mbt =====
// ///|
// pub fn write_immutable() -> Unit {
//   let w : @surface.Wide = { x: 1, y: 2 }
//   w.x = 9
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。