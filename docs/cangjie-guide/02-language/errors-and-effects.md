# 异常与错误模型

> 何时读我：设计 Nop 错误码/异常包装与边界转换。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 使用运行时异常（非 checked）加 `Option<T>` 表达可空值；与 MoonBit 的 checked `raise`/`suberror` 相比，迁移 Nop 时更易保持 Java 侧异常语义，但需自建错误码纪律。

## 1. 本专题结论与 Cangjie 事实

- [S] `Error` 不可继承，代表 VM/系统级错误；`Exception` 可继承，承载 `message` 与 `causedBy`。
- [S] Nop 的 `NopException(code, message)` 可建模为 `open class NopException <: Exception` + `prop code: String` + `causedBy` 链。
- [V] `try { ... } catch (e: Exception) { throw NopException(...) }` 实测通过；因非 checked，接口签名不体现可能抛出的异常，须用文档/测试约束。
- [S] 禁止用异常做正常控制流（例如 EQL 解析失败应返回 `Result`/`Option` 或收集式 `ParseDiag`）。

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
| `Java checked exception` | `Cangjie Exception（unchecked）` |
| `MoonBit suberror + raise` | `自定义 Exception 子类 + try/catch` |
| `Optional<T>` | `Option<T> / ?T` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/02-language/errors-and-effects.md。

## 5. 相关文档

[generics-traits-visibility.md](generics-traits-visibility.md) · [mutability-views-collections.md](mutability-views-collections.md) · [strings-bytes-json-xml.md](strings-bytes-json-xml.md) · [types-and-patterns.md](types-and-patterns.md) · [总路由](../index.md)
