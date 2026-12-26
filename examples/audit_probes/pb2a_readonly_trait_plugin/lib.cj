// 审计探针 pb2a_readonly_trait_plugin（对齐 nop-moonbit examples/audit_probes/pb2a_readonly_trait_plugin）
package pb2a_readonly_trait_plugin

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 plugin.mbt =====
// ///|
// pub(all) struct Plugin {
//   name : String
// }
// 
// ///|
// pub impl @engine.Greets for Plugin with greet(self) {
//   "hi from " + self.name
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。