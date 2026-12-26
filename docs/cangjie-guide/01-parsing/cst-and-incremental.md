# CST 与增量解析

> 何时读我：设计 IDE 语法高亮、增量编辑与错误恢复。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 标准库不提供持久化 CST 或增量解析器；若需编辑器级增量解析，可在词法层用 `std.regex` + 行/偏移快照做局部重扫，或通过 C FFI 接入 tree-sitter。

## 1. 本专题结论与 Cangjie 事实

- [S] `cangjie-language-server` 位于 `official/cangjie_tools/cangjie-language-server`，其增量重解析与诊断策略可作为工程参考。
- [V] 本仓库 `src/doc_lexer` 采用纯函数扫描 + 1-based 行列 Span + 收集式诊断，可复用为轻量增量词法层。
- [E] `prism4cj` 提供标记化策略与语法分发器，适合展示层高亮而非语义解析。

### 支撑事实

- [S] `std.regex` 提供正则；`std.ast` 与编译器源码 `cangjie_compiler/src/lexer`、`parser` 提供词法/语法实现参考。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `stdx.syntax` 提供语法/词法相关工具；`stdx.chir` 提供 CHIR IR 构造与序列化。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/`）
- [E] `commonmark4cj`（Markdown）、`html4cj`（HTML/jsoup 对标）、`prism4cj`（语法高亮）、`xml_stream`（StAX）构成解析生态。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] 社区 `tree-sitter-cangjie` 为 tree-sitter 提供 Cangjie 语法（非本仓库克隆，见生态目录索引）。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/` |
| `~/sources/cangjie/official/cangjie_tools/cangjie-language-server` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/01-parsing/cst-and-incremental.md。

## 5. 相关文档

[delta-merge.md](delta-merge.md) · [parser-generators.md](parser-generators.md) · [parser-landscape.md](parser-landscape.md) · [parser-walkthrough.md](parser-walkthrough.md) · [vm-and-interpreter.md](vm-and-interpreter.md) · [xlang-porting.md](xlang-porting.md) · [总路由](../index.md)
