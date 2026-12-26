# 序列化与资源加载

> 何时读我：设计 JSON/XML/YAML 编解码与虚拟文件系统。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 侧用 `cjfast_json`/`cjson`、`xml_stream`、`yaml4cj` 承接格式层，`std.fs` + 显式 ResourceLoader 承接资源层，编译期生成 DTO 转换器以规避反射依赖。

## 1. 本专题结论与 Cangjie 事实

- [E] `yaml4cj` v1.0.7（cjc 1.2.0）；`xml_stream` v0.0.1（cjc 0.53.4，需核对 1.2.x 兼容性）；`cjfast_json` v1.0.0。
- [V] 默认 SDK 无反射：DTO 序列化不能依赖运行期字段枚举，须显式或生成实现。
- [E] `zip4cj`、`brotli4cj`、`compress4cj` 提供压缩资源支持。

### 支撑事实

- [E] `yaml4cj` v1.0.7（cjcov 85.3%，cjc 1.2.0）提供 YAML 编解码；`toml4cj`、`ini4cj` 提供配置格式解析。（证据：`~/sources/cangjie/ecosystem/yaml4cj/README.md`）
- [E] `xml_stream` 提供 StAX 风格 XML 读写（XML 1.0 + 命名空间）；`xml-ffi` 提供 DOM/SAX；`html4cj` 对标 jsoup。（证据：`~/sources/cangjie/ecosystem/xml_stream/README.md`）
- [E] `cjfast_json`、`cjson`、`msgpack4cj`、`cbor4cj`、`protobuf4cj`、`csv4cj` 覆盖主流文本/二进制数据格式。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] 标准库 `std.encoding` 未提供；扩展库 `stdx.encoding`、`stdx.serialization` 提供编码与序列化支持（需单独构建 stdx）。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/`）
- [S] `cangjie_runtime/stdlib/libs/std/reflect` 源码包含 `TypeInfo`、`ClassTypeInfo`、`EnumTypeInfo`、`FunctionInfo`、`ModifierInfo` 等运行期反射实现。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/`）
- [V] 官网 1.2.1 mac-aarch64 SDK 预编译 `modules/darwin_aarch64_cjnative/std/` **不含 `std.reflect.cjo`**；`import std.reflect.*` 在本机实测报 `can not find package 'std.reflect'`。运行期反射需自行从 `cangjie_runtime` 源码构建并部署，默认 SDK 不可用。（证据：`~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/`）
- [S] 官方开发指南《动态特性》描述 `TypeInfo.of(a)` / `TypeInfo.of<T>()` 等 API，对应源码版本而非默认预编译 SDK。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/xml_stream/README.md` |
| `~/sources/cangjie/ecosystem/yaml4cj/README.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/` |
| `~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../07-serialization-and-resources.md。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [01-error-model.md](01-error-model.md) · [02-no-reflection.md](02-no-reflection.md) · [03-value-and-numeric-model.md](03-value-and-numeric-model.md) · [04-concurrency-and-transactions.md](04-concurrency-and-transactions.md) · [05-persistence-boundary.md](05-persistence-boundary.md) · [06-language-frontend.md](06-language-frontend.md) · [README.md](README.md) · [总路由](../index.md)
