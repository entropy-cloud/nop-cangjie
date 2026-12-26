# 解析器生成器

> 何时读我：评估是否引入生成器而非手写解析器。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 官方未维护 yacc/bison 风格的解析器生成器；`stdx.syntax` 与宏系统可用于构建 EDSL/编译期解析器，复杂文法推荐手写 RD 或外部代码生成。

## 1. 本专题结论与 Cangjie 事实

- [S] 词法宏支持 `quote`/`splice` 与 token 流变换，可在编译期把 DSL 文本转为 Cangjie 代码。
- [S] `official/cangjie_compiler/unittests` 展示大量手写解析测试向量与诊断格式，可作为错误恢复参考。
- [U] 从 ANTLR4 grammar 生成 Cangjie 目标代码尚无官方成熟工具链，需自定义 target 或保留 Java 侧 parser 进程。

### 支撑事实

- [S] `std.regex` 提供正则；`std.ast` 与编译器源码 `cangjie_compiler/src/lexer`、`parser` 提供词法/语法实现参考。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `stdx.syntax` 提供语法/词法相关工具；`stdx.chir` 提供 CHIR IR 构造与序列化。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/`）
- [E] `commonmark4cj`（Markdown）、`html4cj`（HTML/jsoup 对标）、`prism4cj`（语法高亮）、`xml_stream`（StAX）构成解析生态。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] 社区 `tree-sitter-cangjie` 为 tree-sitter 提供 Cangjie 语法（非本仓库克隆，见生态目录索引）。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] 仓颉的词法宏在编译期对 token 流做变换，支持 `quote`/`splice`、语法节点 `Tokens`/`Token`、宏包定义与导入、错误诊断上报。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/Macro/`）
- [S] `std.ast` 提供 AST 节点类型，`stdx.chir` 提供 CHIR 构造/序列化/注解能力，是编译期代码生成（如元模型/反射清单生成）的落点。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/ast/、official/cangjie_stdx/src/stdx/chir/`）
- [S] 注解（annotation）通过 `@!` 自定义宏/注解实现，可携带编译期元数据；与运行期反射不同。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/anno.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_compiler/unittests` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/Macro/` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/anno.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/ast/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/chir/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/01-parsing/parser-generators.md（moonlex/moonyacc 对应 Cangjie 的宏 + stdx.syntax）。

## 5. 相关文档

[cst-and-incremental.md](cst-and-incremental.md) · [delta-merge.md](delta-merge.md) · [parser-landscape.md](parser-landscape.md) · [parser-walkthrough.md](parser-walkthrough.md) · [vm-and-interpreter.md](vm-and-interpreter.md) · [xlang-porting.md](xlang-porting.md) · [总路由](../index.md)
