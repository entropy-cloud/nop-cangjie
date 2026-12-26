# 字符串、字节与 JSON/XML

> 何时读我：处理 Nop 的文本/二进制记录与序列化。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie `String` 为 UTF-8 不可变序列，使用 `${...}` 插值；数值转换在 `std.convert`；JSON/XML/YAML 需依赖 stdx 或 TPC 生态库。

## 1. 本专题结论与 Cangjie 事实

- [V] 字符串插值 `"(${x},${y})"` 与 `std.convert.Int64.parse(s)` / `tryParse(s)` 实测通过；忘记 `import std.convert.*` 会报 `undeclared identifier 'parse'`。
- [E] `cjfast_json`（v1.0.0）与 `cjson`、`msgpack4cj`、`cbor4cj` 覆盖 JSON/二进制序列化；`stdx.serialization` 提供编译期序列化支持。
- [E] `xml_stream` 提供 StAX 读写，`xml-ffi` 提供 DOM/SAX；`yaml4cj` v1.0.7 覆盖 YAML 编解码。

### 支撑事实

- [S] `std.collection` 提供 `Array`、`ArrayList`、`HashMap`、`HashSet`、`LinkedList`、`Queue`、`Deque` 等；`std.collection.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/collection/`）
- [V] `ArrayList<Value>([...])` 构造、`for (v in vals)` 迭代、`xs.size` 访问均已实测。（证据：`docs/cangjie-guide/02-language/mutability-views-collections.md`）
- [S] `String` 是 UTF-8 编码的不可变序列，`ByteArray`/`Array<UInt8>` 表示字节；`StringBuilder` 用于增量拼接；`std.unicode` 提供 Unicode 属性支持。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/core/string.cj`）
- [V] 字符串插值写作 `"${expr}"`，整数字面量按上下文推断具体宽度；`std.convert` 提供 `parse`/`tryParse` 数值转换。（证据：`docs/cangjie-guide/02-language/strings-bytes-json-xml.md`）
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
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/collection/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/core/string.cj` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Jackson ObjectMapper` | `cjfast_json / stdx.serialization` |
| `StAX XMLStreamReader` | `xml_stream` |
| `String.format` | `"${expr}" 插值 + std.convert` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/02-language/strings-bytes-json-xml.md。

## 5. 相关文档

[errors-and-effects.md](errors-and-effects.md) · [generics-traits-visibility.md](generics-traits-visibility.md) · [mutability-views-collections.md](mutability-views-collections.md) · [types-and-patterns.md](types-and-patterns.md) · [总路由](../index.md)
