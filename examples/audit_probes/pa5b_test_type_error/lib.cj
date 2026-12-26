// 审计探针 pa5b_test_type_error（对齐 nop-moonbit examples/audit_probes/pa5b_test_type_error）
package pa5b_test_type_error

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 blackbox_test.mbt =====
// test "type error inside a blackbox test file" {
//   let y : String = 42
//   ignore(y)
//   assert_true(true)
// }
// 

// ===== 原 MoonBit 探针 lib.mbt =====
// ///|
// pub fn one() -> Int {
//   1
// }
// 
// ///|
// test "type error inside an inline test block" {
//   let x : Int = "not an int"
//   ignore(x)
//   assert_eq(one(), 1)
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。