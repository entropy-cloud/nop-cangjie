# 解析器生态全景

> 何时读我：为 XLang / XPL / XPath / Delta 选择 Cangjie 解析实现。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 的解析生态分为四类：手写递归下降 + `std.regex`（默认）、编译器自有的 lexer/parser 架构参考、生态格式解析库（yaml4cj/xml_stream/html4cj/commonmark4cj）、以及通过 C FFI 复用的 tree-sitter 语法。

## 1. 本专题结论与 Cangjie 事实

- [S] 编译器前端 `cangjie_compiler/src` 包含词法、语法、宏展开与语义分析，可作为手写递归下降与错误恢复的设计参考。
- [S] `stdx.syntax` 与 `stdx.chir` 提供语法工具与 CHIR IR，适合做语言前端与编译期变换。
- [E] `xml_stream` 的 StAX 风格流式接口适合 Nop XML 配置与 XLang 文件；`yaml4cj` v1.0.7 覆盖率 85.3%，适合 YAML 配置层。
- [U] tree-sitter-cangjie 语法包在社区可见但未纳入 `~/sources/cangjie` 克隆清单，若用于编辑器需另行验证与 C FFI 绑定。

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

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `ANTLR4 (Java)` | `手写 RD + std.regex / stdx.syntax` |
| `Jackson XML / DOM4J` | `xml_stream (StAX) / xml-ffi (DOM/SAX)` |
| `SnakeYAML` | `yaml4cj` |
| `tree-sitter` | `C FFI 绑定（未验证）` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/01-parsing/parser-landscape.md，结论按 Cangjie 生态重写。

## 5. 相关文档

[cst-and-incremental.md](cst-and-incremental.md) · [delta-merge.md](delta-merge.md) · [parser-generators.md](parser-generators.md) · [parser-walkthrough.md](parser-walkthrough.md) · [vm-and-interpreter.md](vm-and-interpreter.md) · [xlang-porting.md](xlang-porting.md) · [总路由](../index.md)
