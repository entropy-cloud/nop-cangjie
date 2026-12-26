// 审计探针 pc1a_quickcheck_two_args（对齐 nop-moonbit examples/audit_probes/pc1a_quickcheck_two_args）
package pc1a_quickcheck_two_args

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 lib.mbt =====
// ///|
// test "addition is commutative" {
//   @quickcheck.check((x : Int32, y : Int32) => x + y == y + x)
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。