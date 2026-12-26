# GraphQL SDL 子集解析器

> 何时读我：实现 GraphQL schema 的 lexer/parser/AST/printer。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

SDL 子集覆盖 scalar/type/field/argument/enum，AST 用 `enum` + `struct` 表达，printer 保证 AST → 文本 → AST 往返一致。

## 1. 本专题结论与 Cangjie 事实

- [V] `examples/web/graphql_schema` 实现并测试 SDL 子集往返；对应 nop-moonbit WI9 的提升来源。

### 支撑事实

- [S] `std.regex` 提供正则；`std.ast` 与编译器源码 `cangjie_compiler/src/lexer`、`parser` 提供词法/语法实现参考。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `stdx.syntax` 提供语法/词法相关工具；`stdx.chir` 提供 CHIR IR 构造与序列化。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/`）
- [E] `commonmark4cj`（Markdown）、`html4cj`（HTML/jsoup 对标）、`prism4cj`（语法高亮）、`xml_stream`（StAX）构成解析生态。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] 社区 `tree-sitter-cangjie` 为 tree-sitter 提供 Cangjie 语法（非本仓库克隆，见生态目录索引）。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] 基础类型：`Int8/16/32/64`、`UInt8/16/32/64`、`Float32/64`、`Bool`、`Rune`、`String`、`Unit`、`Nothing`；`Byte` 是 `UInt8` 别名。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/`）
- [S] `class` 引用类型可继承；`struct` 值类型不可继承；`interface` 支持子类型多态与默认实现；`enum` 是代数数据类型（ADT），支持递归与 `...` 非穷尽构造器。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md`）
- [V] `enum` 构造器参数是位置参数，不支持 MoonBit 风格的具名标签；`Bool`、`Int` 等内置类型名是关键字，同名构造器须反引号转义或改名（如 `BoolVal`/`IntVal`）。（证据：`docs/cangjie-guide/02-language/types-and-patterns.md`）
- [S] `match (expr) { case Pat => ... }` 要求穷尽；支持通配符、绑定、枚举解构、类型模式与守卫。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md`）
- [S] `extension` 可为已有类型添加成员函数/属性或实现接口（extension visibility 与包边界相关）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `graphql-java` | `Cangjie 手写 lexer/parser + enum AST` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md。

## 5. 相关文档

[00-index.md](00-index.md) · [01-ecosystem-matrix.md](01-ecosystem-matrix.md) · [02-server-models.md](02-server-models.md) · [03-data-access.md](03-data-access.md) · [04-graphql-orm-status.md](04-graphql-orm-status.md) · [05-recommended-architecture.md](05-recommended-architecture.md) · [06-minimal-http.md](06-minimal-http.md) · [07-pg-crud.md](07-pg-crud.md) · [08-fullstack-notes.md](08-fullstack-notes.md) · [10-graphql-exec.md](10-graphql-exec.md) · [11-closeout.md](11-closeout.md) · [总路由](../index.md)
