// 审计探针 pa8_unsupported_tests（对齐 nop-moonbit examples/audit_probes/pa8_unsupported_tests）
package pa8_unsupported_tests

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 lib.mbt =====
// ///|
// async test "async test is unsupported on wasm-gc" {
//   @asy.sleep(1)
//   assert_true(true)
// }
// 
// ///|
// test "panic indexing out of bounds aborts (unsupported on native)" {
//   let a = [1, 2]
//   ignore(a[5])
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。