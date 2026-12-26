# 凭证、成本与库存

> 何时读我：迁移 ERP 的借贷平衡、成本核算与库存流水算法。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

这类逻辑属于精确数值与确定性排序的纯计算；Cangjie `Int64`/十进制字符串包装 + 显式舍入规则可保持与 Java 一致。

## 1. 本专题结论与 Cangjie 事实

- [S] 整数溢出检查与 `std.math.numeric` 提供数值基础；金额建议以最小货币单位的 `Int64` 或显式 Decimal 字符串承载。
- [V] `examples/prototypes/porting_verify/voucher_cost` 对齐验证向量。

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

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../02-voucher-cost-inventory.md。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [01-domain-model-and-delta.md](01-domain-model-and-delta.md) · [03-state-machine-and-auth.md](03-state-machine-and-auth.md) · [04-data-scale-and-performance.md](04-data-scale-and-performance.md) · [README.md](README.md) · [总路由](../index.md)
