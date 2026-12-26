// 审计探针 pb2c_bare_trait_field（对齐 nop-moonbit examples/audit_probes/pb2c_bare_trait_field）
package pb2c_bare_trait_field

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 registry.mbt =====
// ///|
// pub(all) struct Registry {
//   ops : @engine.Greets
// }
// 
// ///|
// pub fn greet_via(g : @engine.Greets) -> String {
//   g.greet()
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。