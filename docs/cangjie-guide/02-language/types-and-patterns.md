# 类型与模式匹配

> 何时读我：写 Cangjie 值模型、AST 或错误类型时查本页。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 将面向对象与代数数据类型结合：`class` 承载继承多态，`struct` 承载轻量值语义，`enum` 承载 sealed ADT，配合 `match` 穷尽检查。

## 1. 本专题结论与 Cangjie 事实

- [S] 整数宽度固定（Int8/16/32/64 与 UInt 系列），`Byte = UInt8`；没有像 MoonBit `Int` 那样的上下文重载默认整数类型，声明字段时必须显式宽度。
- [V] `enum` 构造器参数是位置的：`| Exponential(Int64, Int64)`；写 `Exponential(base: Int64, max: Int64)` 会编译失败。
- [V] `Bool`、`Int` 等预定义类型名是关键字，不能作为 enum 构造器名；使用 `BoolVal`/`IntVal` 或反引号转义 `` `Bool` ``。
- [S] `match (v) { case Null => ... case IntVal(n) => ... }` 分支必须穷尽，编译器保证新增构造器时暴露遗漏。

### 支撑事实

- [S] 基础类型：`Int8/16/32/64`、`UInt8/16/32/64`、`Float32/64`、`Bool`、`Rune`、`String`、`Unit`、`Nothing`；`Byte` 是 `UInt8` 别名。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/`）
- [S] `class` 引用类型可继承；`struct` 值类型不可继承；`interface` 支持子类型多态与默认实现；`enum` 是代数数据类型（ADT），支持递归与 `...` 非穷尽构造器。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md`）
- [V] `enum` 构造器参数是位置参数，不支持 MoonBit 风格的具名标签；`Bool`、`Int` 等内置类型名是关键字，同名构造器须反引号转义或改名（如 `BoolVal`/`IntVal`）。（证据：`docs/cangjie-guide/02-language/types-and-patterns.md`）
- [S] `match (expr) { case Pat => ... }` 要求穷尽；支持通配符、绑定、枚举解构、类型模式与守卫。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md`）
- [S] `extension` 可为已有类型添加成员函数/属性或实现接口（extension visibility 与包边界相关）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md`）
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
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/collection/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/core/string.cj` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Java sealed interface + record` | `enum + struct` |
| `Java instanceof 链` | `match (value) 穷尽匹配` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/02-language/types-and-patterns.md；所有示例均经 cjc 1.2.1 验证。

## 5. 相关文档

[errors-and-effects.md](errors-and-effects.md) · [generics-traits-visibility.md](generics-traits-visibility.md) · [mutability-views-collections.md](mutability-views-collections.md) · [strings-bytes-json-xml.md](strings-bytes-json-xml.md) · [总路由](../index.md)
