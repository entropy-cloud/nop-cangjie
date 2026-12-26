# porting_verify/ts_types（Cangjie 移植）

对齐 `~/app/nop-moonbit/examples/prototypes/porting_verify/ts_types`。

- 主题：TS 类型映射验证（literal union/discriminated union/open union/optional/工具类型）
- 指南锚点：`docs/cangjie-guide/07-porting-difficulties/nop-chaos-flux/03-ts-types.md`
- Cangjie 语义映射：MoonBit `raise` → `throw`（异常类）或显式 `Res` 枚举；`Result[T,E]` → `Res<T,E>`；
  trait-object 注入 → 接口引用或函数类型；不可变结构 → `struct`/`let`，可变槽 → `class`/`var`。
- 验证：`source ~/sources/cangjie/sdk/cangjie/envsetup.sh && cd examples/prototypes/porting_verify/ts_types && cjpm build && cjpm test`
- 差异登记：见 `docs/cangjie-guide/07-porting-difficulties/` 对应文档与对齐说明头。
