// 审计探针 pb1_owner（对齐 nop-moonbit examples/audit_probes/pb1_owner）
package pb1_owner

// 探测目标：见 README 与原探针注释。

// ===== 原 MoonBit 探针 device.mbt =====
// ///|
// pub(all) struct Device {
//   id : Int
//   mut version : Int
// }
// 
// ///|
// pub fn Device::touch(self : Device) -> Int {
//   self.version + 1
// }
// 

// Cangjie 侧结论占位：探针结论由 docs/audits 对应条目登记；
// 需要实测时取消注释对应诊断代码片段并在 cjpm build 下观察输出。