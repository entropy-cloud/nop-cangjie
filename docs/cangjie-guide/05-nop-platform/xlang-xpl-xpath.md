# XLang / XPL / XPath

> 何时读我：移植 Nop 的模板与路径查询语言。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

XPL 模板编译与 XPath 子集求值属于树遍历算法，在 Cangjie 中以 `enum XNode` + 递归函数实现；XML 解析交给 `xml_stream` 或自研 DOM 层。

## 1. 本专题结论与 Cangjie 事实

- [E] `xml_stream` 提供 StAX 风格流式读写；若需要随机访问的 XNode 树，需在其上构建 DOM 缓存。
- [V] `src/doc_ast` 与 `src/doc_lexer` 提供 Cangjie 词法/AST 的工程范式。

### 支撑事实

- [S] `std.regex` 提供正则；`std.ast` 与编译器源码 `cangjie_compiler/src/lexer`、`parser` 提供词法/语法实现参考。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `stdx.syntax` 提供语法/词法相关工具；`stdx.chir` 提供 CHIR IR 构造与序列化。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/`）
- [E] `commonmark4cj`（Markdown）、`html4cj`（HTML/jsoup 对标）、`prism4cj`（语法高亮）、`xml_stream`（StAX）构成解析生态。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] 社区 `tree-sitter-cangjie` 为 tree-sitter 提供 Cangjie 语法（非本仓库克隆，见生态目录索引）。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `yaml4cj` v1.0.7（cjcov 85.3%，cjc 1.2.0）提供 YAML 编解码；`toml4cj`、`ini4cj` 提供配置格式解析。（证据：`~/sources/cangjie/ecosystem/yaml4cj/README.md`）
- [E] `xml_stream` 提供 StAX 风格 XML 读写（XML 1.0 + 命名空间）；`xml-ffi` 提供 DOM/SAX；`html4cj` 对标 jsoup。（证据：`~/sources/cangjie/ecosystem/xml_stream/README.md`）
- [E] `cjfast_json`、`cjson`、`msgpack4cj`、`cbor4cj`、`protobuf4cj`、`csv4cj` 覆盖主流文本/二进制数据格式。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] 标准库 `std.encoding` 未提供；扩展库 `stdx.encoding`、`stdx.serialization` 提供编码与序列化支持（需单独构建 stdx）。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/xml_stream/README.md` |
| `~/sources/cangjie/ecosystem/yaml4cj/README.md` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md。

## 5. 相关文档

[ai-and-tooling.md](ai-and-tooling.md) · [concurrency-and-transactions.md](concurrency-and-transactions.md) · [data-formats-and-records.md](data-formats-and-records.md) · [hosts-and-runtime.md](hosts-and-runtime.md) · [kernel-core.md](kernel-core.md) · [model-first-and-codegen.md](model-first-and-codegen.md) · [network-and-protocols.md](network-and-protocols.md) · [persistence-and-orm.md](persistence-and-orm.md) · [platform-landscape.md](platform-landscape.md) · [query-rpc-dto.md](query-rpc-dto.md) · [remaining-modules.md](remaining-modules.md) · [resources-and-cache.md](resources-and-cache.md)
