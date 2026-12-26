# 错误模型迁移

> 何时读我：设计 NopException 与 Java/MoonBit 边界的错误转换。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 的 `Error`/`Exception` 与 Java 异常语义接近，但非 checked；Nop 的错误码谱系需显式建模为 `NopException(code, message, causedBy)` 并约定「业务校验不抛异常」。

## 1. 本专题结论与 Cangjie 事实

- [S] `Error` 不可继承；`Exception` 可继承并提供 `message`/`causedBy`/`printStackTrace()`。
- [V] 自定义 `open class NopException <: Exception` + `try/catch` 已实测；因 unchecked，调用方不会在编译期被强制处理，需在公共 API 文档标注错误码。
- [V] `examples/prototypes/value_and_errors/error_model.cj` 给出错误码、包装与边界转换原型。
- [U] 与 Java 宿主的异常跨 FFI 边界转换需逐类映射，暂未实测。

### 支撑事实

- [S] 异常分层：`Error` 描述运行时系统内部错误/资源耗尽（不可继承）；`Exception` 描述逻辑/IO 错误，可继承自定义；提供 `message`、`causedBy`、`toString()`、`printStackTrace()`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/exception_overview.md`）
- [S] `try { } catch (e: ExceptionType) { } finally { }`；异常非 checked，编译器不要求逐层声明或捕获，与 MoonBit 的 `raise`/`suberror` checked error 模型根本不同。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/handle.md`）
- [S] `Option<T>` / `?T` 与 `?` 传播算子用于可空值；`getOrThrow()` 在缺失时将 Option 转为异常。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/option_type.md`）
- [V] 自定义 `open class NopException <: Exception` + `try/catch` + `throw` 实测通过；Nop 的 `NopException` 错误码谱系可用异常包装保留 code/message/causedBy。（证据：`docs/cangjie-guide/07-porting-difficulties/nop-platform/01-error-model.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/option_type.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/exception_overview.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/handle.md` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `NopException(code)` | `NopException <: Exception + code 字段` |
| `MoonBit raise/suberror` | `catch(Exception) + 显式错误码枚举` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../01-error-model.md；MoonBit 的 checked error 结论替换为 Cangjie unchecked Exception 结论。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [02-no-reflection.md](02-no-reflection.md) · [03-value-and-numeric-model.md](03-value-and-numeric-model.md) · [04-concurrency-and-transactions.md](04-concurrency-and-transactions.md) · [05-persistence-boundary.md](05-persistence-boundary.md) · [06-language-frontend.md](06-language-frontend.md) · [07-serialization-and-resources.md](07-serialization-and-resources.md) · [README.md](README.md) · [总路由](../index.md)
