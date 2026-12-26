# 泛型、接口与可见性

> 何时读我：设计模块公共 API 与扩展点。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 的 `interface` 对应 Java 接口并支持泛型约束与扩展实现；可见性由 `private`/`internal`/`protected`/`public` 与模块/包层级共同决定。

## 1. 本专题结论与 Cangjie 事实

- [S] 泛型约束写作 `func f<T> (x: T) where T <: Comparable<T>`；`in`/`out` 声明处型变由接口定义指定。
- [S] `extension` 可为外部类型追加接口实现或成员方法，但可见性受原始类型与扩展包规则约束。
- [V] 模块根包声明名必须与 `cjpm.toml` 的 `name` 一致，否则 `cjpm build` 报 `the package name ... is wrong`。

### 支撑事实

- [S] 泛型类/接口/结构体/函数/枚举与泛型约束 `where T <: Interface`；泛型型变上有 `in`/`out` 等声明处型变规则。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/generic/`）
- [S] 访问修饰符：`private`/`internal`/`protected`/`public`；类可 `open`/`abstract`/`sealed`/`final`，包级可见性由包路径与模块边界决定。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/access_rules.md`）
- [S] `std.deriving` + `@!` / deriving 宏支持编译期派生（JSON、ToString、Eq 等），区别于 MoonBit 的 `#derive(...)`。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/deriving/`）
- [S] 基础类型：`Int8/16/32/64`、`UInt8/16/32/64`、`Float32/64`、`Bool`、`Rune`、`String`、`Unit`、`Nothing`；`Byte` 是 `UInt8` 别名。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/`）
- [S] `class` 引用类型可继承；`struct` 值类型不可继承；`interface` 支持子类型多态与默认实现；`enum` 是代数数据类型（ADT），支持递归与 `...` 非穷尽构造器。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md`）
- [V] `enum` 构造器参数是位置参数，不支持 MoonBit 风格的具名标签；`Bool`、`Int` 等内置类型名是关键字，同名构造器须反引号转义或改名（如 `BoolVal`/`IntVal`）。（证据：`docs/cangjie-guide/02-language/types-and-patterns.md`）
- [S] `match (expr) { case Pat => ... }` 要求穷尽；支持通配符、绑定、枚举解构、类型模式与守卫。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md`）
- [S] `extension` 可为已有类型添加成员函数/属性或实现接口（extension visibility 与包边界相关）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/access_rules.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/generic/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/deriving/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Java interface / generics` | `interface / where T <: Bound` |
| `Java package-private` | `internal（模块内可见）` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/02-language/generics-traits-visibility.md。

## 5. 相关文档

[errors-and-effects.md](errors-and-effects.md) · [mutability-views-collections.md](mutability-views-collections.md) · [strings-bytes-json-xml.md](strings-bytes-json-xml.md) · [types-and-patterns.md](types-and-patterns.md) · [总路由](../index.md)
