// 审计探针 pb6_argv（对齐 nop-moonbit examples/audit_probes/pb6_argv）
package pb6_argv

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 main.mbt =====
// ///|
// fn main {
//   let args = @env.args()
//   println("argc=\{args.length()}")
//   for i, a in args {
//     println("arg[\{i}]=\{a}")
//   }
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。