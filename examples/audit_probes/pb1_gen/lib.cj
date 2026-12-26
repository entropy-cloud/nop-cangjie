// 审计探针 pb1_gen（对齐 nop-moonbit examples/audit_probes/pb1_gen）
package pb1_gen

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 gen_reflect.mbt =====
// ///|
// impl @engine.BeanOps for @owner.Device with get_prop(self, name) {
//   match name {
//     "id" => self.id
//     _ => raise @engine.EvalError::UndefinedMember(name)
//   }
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。