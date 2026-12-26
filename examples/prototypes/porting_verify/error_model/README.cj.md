# porting_verify/error_model（Cangjie 移植）

对齐 `~/app/nop-moonbit/examples/prototypes/porting_verify/error_model`。

- 主题：错误模型验证（域异常 + ErrCtx + Result 边界降级）
- 指南锚点：`docs/cangjie-guide/07-porting-difficulties/nop-platform/01-error-model.md`
- Cangjie 语义映射：MoonBit `raise` → `throw`（异常类）或显式 `Res` 枚举；`Result[T,E]` → `Res<T,E>`；
  trait-object 注入 → 接口引用或函数类型；不可变结构 → `struct`/`let`，可变槽 → `class`/`var`。
- 验证：`source ~/sources/cangjie/sdk/cangjie/envsetup.sh && cd examples/prototypes/porting_verify/error_model && cjpm build && cjpm test`
- 差异登记：见 `docs/cangjie-guide/07-porting-difficulties/` 对应文档与对齐说明头。
