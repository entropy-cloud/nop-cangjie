// 审计探针 pb2b_open_trait_app（对齐 nop-moonbit examples/audit_probes/pb2b_open_trait_app）
package pb2b_open_trait_app

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 app.mbt =====
// ///|
// fn all_greetings(xs : Array[&@engine.Greets]) -> String {
//   let buf = StringBuilder()
//   for x in xs {
//     buf.write_string(x.greet())
//     buf.write_char('\n')
//   }
//   buf.to_string()
// }
// 
// ///|
// pub fn run() -> String {
//   let p : @plugin.Plugin = { name: "third-party" }
//   all_greetings([p as &@engine.Greets])
// }
// 
// ///|
// test "third-party type dispatches through a foreign open trait object" {
//   assert_eq(run(), "hi from third-party\n")
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。