// 审计探针 pc4_async_without_experimental_option（对齐 nop-moonbit examples/audit_probes/pc4_async_without_experimental_option）
package pc4_async_without_experimental_option

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 lib.mbt =====
// ///|
// async test "async test without the allow-experimental-packages option" {
//   @asy.sleep(1)
//   assert_true(true)
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。