// 审计探针 pb7a_using_alias（对齐 nop-moonbit examples/audit_probes/pb7a_using_alias）
package pb7a_using_alias

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 facade.mbt =====
// ///|
// using @sub { hi }
// 
// ///|
// using @sub { trait Greets }
// 
// ///|
// pub fn call_alias() -> Int {
//   hi()
// }
// 
// ///|
// pub fn describe(g : &Greets) -> String {
//   g.greet()
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。