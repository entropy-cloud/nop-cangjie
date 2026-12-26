# Nop XLang / Flux 映射

> 何时读我：把 Nop 的 XLang 与 chaos-flux 语义映射到 Cangjie。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

XLang 表达式/模板/规则可映射到 Cangjie `enum` + `match` + 尾随 lambda EDSL；flux 内核的状态/表达式求值可用 enum VM 实现，UI 层保留原生/ArkTS/TS。

## 1. 本专题结论与 Cangjie 事实

- [V] `examples/prototypes/enum_vm` 提供与 MoonBit 版同构的指令集与 VM 原型。
- [S] 词法宏与尾随 lambda 适合实现声明式 DSL（如 `view { ... }`、`when { ... }`）。
- [E] `CangjieMagic` 的 Agent DSL 展示 Cangjie 声明式 DSL 的工程实践。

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
- [S] 仓颉的词法宏在编译期对 token 流做变换，支持 `quote`/`splice`、语法节点 `Tokens`/`Token`、宏包定义与导入、错误诊断上报。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/Macro/`）
- [S] `std.ast` 提供 AST 节点类型，`stdx.chir` 提供 CHIR 构造/序列化/注解能力，是编译期代码生成（如元模型/反射清单生成）的落点。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/ast/、official/cangjie_stdx/src/stdx/chir/`）
- [S] 注解（annotation）通过 `@!` 自定义宏/注解实现，可携带编译期元数据；与运行期反射不同。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/anno.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/Macro/` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/anno.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/ast/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/chir/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/04-porting/nop-xlang-flux-mapping.md。

## 5. 相关文档

[java-to-cangjie.md](java-to-cangjie.md) · [ts-react-to-cangjie.md](ts-react-to-cangjie.md) · [总路由](../index.md)
