// 审计探针 pb5_derive_builtin（对齐 nop-moonbit examples/audit_probes/pb5_derive_builtin）
package pb5_derive_builtin

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 point.mbt =====
// #derive(ToJson, FromJson, Eq, Debug)
// pub(all) struct Point {
//   x : Int
//   y : Int
// }
// 
// // A derived impl is still an `impl`: dot syntax needs the explicit promotion (G6).
// ///|
// pub extend Point with ToJson::{to_json}
// 
// ///|
// test "built-in derive round-trips through Json (after explicit extend)" {
//   let p : Point = { x: 1, y: 2 }
//   let j = p.to_json()
//   let back : Point = @json.from_json(j)
//   assert_eq(back, { x: 1, y: 2 })
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。