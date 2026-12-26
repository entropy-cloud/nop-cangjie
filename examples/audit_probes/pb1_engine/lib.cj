// 审计探针 pb1_engine（对齐 nop-moonbit examples/audit_probes/pb1_engine）
package pb1_engine

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 bean_ops.mbt =====
// #derive(Debug, Eq)
// pub(all) suberror EvalError {
//   UndefinedMember(String)
// }
// 
// ///|
// pub(open) trait BeanOps {
//   get_prop(Self, String) -> Int raise EvalError
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。