# porting_verify/cep_shadow（Cangjie 移植）

对齐 `~/app/nop-moonbit/examples/prototypes/porting_verify/cep_shadow`。

- 主题：CEP 规则影子验证（窗口边界/滑动覆盖/三模式/影子 merge/限流管线）
- 指南锚点：`docs/cangjie-guide/07-porting-difficulties/nop-app-iot/03-cep-rule-shadow.md`
- Cangjie 语义映射：MoonBit `raise` → `throw`（异常类）或显式 `Res` 枚举；`Result[T,E]` → `Res<T,E>`；
  trait-object 注入 → 接口引用或函数类型；不可变结构 → `struct`/`let`，可变槽 → `class`/`var`。
- 验证：`source ~/sources/cangjie/sdk/cangjie/envsetup.sh && cd examples/prototypes/porting_verify/cep_shadow && cjpm build && cjpm test`
- 差异登记：见 `docs/cangjie-guide/07-porting-difficulties/` 对应文档与对齐说明头。
