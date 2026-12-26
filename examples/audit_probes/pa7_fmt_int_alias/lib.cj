// 审计探针 pa7_fmt_int_alias（对齐 nop-moonbit examples/audit_probes/pa7_fmt_int_alias）
package pa7_fmt_int_alias

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 lib.mbt =====
// ///|
// pub struct Layer {
//   priority : Int
//   extends_super : Bool
// }
// 
// ///|
// pub fn make_layer(priority : Int, extends_super : Bool) -> Layer {
//   { priority, extends_super }
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。