# 内核与核心值模型

> 何时读我：设计 nop-core 的 Value / 错误 / 通用工具。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

`nop-core` 承载统一 `Value` 谱系、`NopException` 与错误码、重试/回溯工具；Cangjie 的 `enum` + `struct` + `Exception` 可直接表达。

## 1. 本专题结论与 Cangjie 事实

- [V] 值谱系收敛到单一 `Value` enum：`Null | BoolVal(Bool) | IntVal(Int64) | DecimalVal(String) | Str(String) | List(ArrayList<Value>) | Map(...) | Bean(...)`；避免多套 Value 定义漂移。
- [V] `src/lib/backoff.cj` 提供 `Policy` 与 `delayMs`，已通过 `cjpm test`。
- [S] `std.overflow` 提供溢出检查，`std.math.numeric` 提供定点/高精度数值基础。

### 支撑事实

- [S] 基础类型：`Int8/16/32/64`、`UInt8/16/32/64`、`Float32/64`、`Bool`、`Rune`、`String`、`Unit`、`Nothing`；`Byte` 是 `UInt8` 别名。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/`）
- [S] `class` 引用类型可继承；`struct` 值类型不可继承；`interface` 支持子类型多态与默认实现；`enum` 是代数数据类型（ADT），支持递归与 `...` 非穷尽构造器。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md`）
- [V] `enum` 构造器参数是位置参数，不支持 MoonBit 风格的具名标签；`Bool`、`Int` 等内置类型名是关键字，同名构造器须反引号转义或改名（如 `BoolVal`/`IntVal`）。（证据：`docs/cangjie-guide/02-language/types-and-patterns.md`）
- [S] `match (expr) { case Pat => ... }` 要求穷尽；支持通配符、绑定、枚举解构、类型模式与守卫。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md`）
- [S] `extension` 可为已有类型添加成员函数/属性或实现接口（extension visibility 与包边界相关）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md`）
- [S] 异常分层：`Error` 描述运行时系统内部错误/资源耗尽（不可继承）；`Exception` 描述逻辑/IO 错误，可继承自定义；提供 `message`、`causedBy`、`toString()`、`printStackTrace()`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/exception_overview.md`）
- [S] `try { } catch (e: ExceptionType) { } finally { }`；异常非 checked，编译器不要求逐层声明或捕获，与 MoonBit 的 `raise`/`suberror` checked error 模型根本不同。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/handle.md`）
- [S] `Option<T>` / `?T` 与 `?` 传播算子用于可空值；`getOrThrow()` 在缺失时将 Option 转为异常。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/option_type.md`）
- [V] 自定义 `open class NopException <: Exception` + `try/catch` + `throw` 实测通过；Nop 的 `NopException` 错误码谱系可用异常包装保留 code/message/causedBy。（证据：`docs/cangjie-guide/07-porting-difficulties/nop-platform/01-error-model.md`）
- [S] `std.collection` 提供 `Array`、`ArrayList`、`HashMap`、`HashSet`、`LinkedList`、`Queue`、`Deque` 等；`std.collection.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/collection/`）
- [V] `ArrayList<Value>([...])` 构造、`for (v in vals)` 迭代、`xs.size` 访问均已实测。（证据：`docs/cangjie-guide/02-language/mutability-views-collections.md`）
- [S] `String` 是 UTF-8 编码的不可变序列，`ByteArray`/`Array<UInt8>` 表示字节；`StringBuilder` 用于增量拼接；`std.unicode` 提供 Unicode 属性支持。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/core/string.cj`）
- [V] 字符串插值写作 `"${expr}"`，整数字面量按上下文推断具体宽度；`std.convert` 提供 `parse`/`tryParse` 数值转换。（证据：`docs/cangjie-guide/02-language/strings-bytes-json-xml.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/option_type.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/exception_overview.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/handle.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/collection/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/core/string.cj` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Nop Core Value / IValue` | `enum Value（单一谱系）` |
| `NopException` | `open class NopException <: Exception` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/05-nop-platform/kernel-core.md。

## 5. 相关文档

[ai-and-tooling.md](ai-and-tooling.md) · [concurrency-and-transactions.md](concurrency-and-transactions.md) · [data-formats-and-records.md](data-formats-and-records.md) · [hosts-and-runtime.md](hosts-and-runtime.md) · [model-first-and-codegen.md](model-first-and-codegen.md) · [network-and-protocols.md](network-and-protocols.md) · [persistence-and-orm.md](persistence-and-orm.md) · [platform-landscape.md](platform-landscape.md) · [query-rpc-dto.md](query-rpc-dto.md) · [remaining-modules.md](remaining-modules.md) · [resources-and-cache.md](resources-and-cache.md) · [reusable-modules.md](reusable-modules.md)
