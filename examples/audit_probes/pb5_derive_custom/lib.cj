// 审计探针 pb5_derive_custom（对齐 nop-moonbit examples/audit_probes/pb5_derive_custom）
package pb5_derive_custom

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 custom.mbt =====
// ///|
// pub trait BeanOps {
//   get(Self) -> Int
// }
// 
// #derive(BeanOps)
// pub(all) struct S {
//   v : Int
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。