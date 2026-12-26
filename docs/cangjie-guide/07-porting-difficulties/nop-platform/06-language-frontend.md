# 语言前端迁移

> 何时读我：评估 XLang/EQL/GraphQL 前端的重写范围。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

词法与递归下降解析器在 Cangjie 中可直接实现；ANTLR4 生成的 Java parser 无法直接转换，需按语法规则重写或经进程边界调用。

## 1. 本专题结论与 Cangjie 事实

- [V] `eql_subset`、`graphql_schema` 原型已实现 lexer/parser/AST/printer 闭环。
- [E] `j2cj` 可辅助转换手写 Java 类，但对 ANTLR 生成代码不保证可用。
- [U] `std.regex` 在大文件上的性能与回溯行为未做基准测试。

### 支撑事实

- [S] `std.regex` 提供正则；`std.ast` 与编译器源码 `cangjie_compiler/src/lexer`、`parser` 提供词法/语法实现参考。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `stdx.syntax` 提供语法/词法相关工具；`stdx.chir` 提供 CHIR IR 构造与序列化。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/`）
- [E] `commonmark4cj`（Markdown）、`html4cj`（HTML/jsoup 对标）、`prism4cj`（语法高亮）、`xml_stream`（StAX）构成解析生态。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] 社区 `tree-sitter-cangjie` 为 tree-sitter 提供 Cangjie 语法（非本仓库克隆，见生态目录索引）。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `j2cj`（Cangjie-SIG）是基于 AST 转换的 Java→Cangjie 源码转换工具，支持自定义 API 映射与 IDEA 插件，产出需人工复核。（证据：`~/sources/cangjie/extra/j2cj/README.md`）
- [E] `cjbind` 自动生成 C 头文件到 Cangjie FFI 声明；`cli-cj` v0.4.1 提供声明式 CLI 子命令/参数/帮助生成。（证据：`~/sources/cangjie/ecosystem/cjbind/README.md、extra/cli-cj/README.md`）
- [E] `CangjieMagic` 是基于 Cangjie 的 LLM Agent DSL，支持 MCP、Agent DSL 与任务规划；`quartz4cj` 对标 Quartz、`log-cj` 对标 logback、`eventbus4cj` 对标 GreenRobot EventBus。（证据：`~/sources/cangjie/extra/CangjieMagic/README.md、ecosystem/TPC-Resource/TPC-Compare.md`）
- [E] TPC-Resource 收录 149 个组件 URL；TPC-Compare 给出仓颉库与 Android/HarmonyOS 三方库的对标表。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md、ecosystem/TPC-Resource/TPC-Compare.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/TPC-Resource/TPC-Compare.md` |
| `~/sources/cangjie/ecosystem/cjbind/README.md` |
| `~/sources/cangjie/extra/cli-cj/README.md` |
| `~/sources/cangjie/extra/CangjieMagic/README.md` |
| `~/sources/cangjie/ecosystem/TPC-Resource/TPC-Compare.md` |
| `~/sources/cangjie/extra/j2cj/README.md` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../06-language-frontend.md。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [01-error-model.md](01-error-model.md) · [02-no-reflection.md](02-no-reflection.md) · [03-value-and-numeric-model.md](03-value-and-numeric-model.md) · [04-concurrency-and-transactions.md](04-concurrency-and-transactions.md) · [05-persistence-boundary.md](05-persistence-boundary.md) · [07-serialization-and-resources.md](07-serialization-and-resources.md) · [README.md](README.md) · [总路由](../index.md)
