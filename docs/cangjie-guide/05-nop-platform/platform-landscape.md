# Nop 平台迁移全景

> 何时读我：从平台视角评估 Cangjie 承接 Nop 各层的可行性。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

按 Nop 的 kernel/runtime/data/service/engines/formats/AI 分层逐项对照 Cangjie 标准库、stdx 与 TPC 生态；优势在 Java 语法亲和、CDBC、宏与原生性能，短板在默认 SDK 无反射、stdx/TPC 版本碎片化与浏览器端能力。

## 1. 本专题结论与 Cangjie 事实

- [V] 本机实测 `cjpm build`/`cjpm test` 与多特性综合探针；`std.reflect` 在预编译 SDK 中缺失。
- [E] TPC-Resource 收录 149 个组件 URL，覆盖网络、数据库、格式、安全、日志、调度等 Nop 所需的主要外部能力。

### 支撑事实

- [S] 仓颉是用于全场景应用开发的静态强类型、多范式语言，兼顾开发效率与运行性能；支持函数式、命令式、面向对象与声明式 UI/EDSL。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [S] 双后端：CJNative 编译为原生二进制；CJVM 编译为字节码在虚拟机运行（当前 CJVM 仅 Linux SDK 提供，本机 1.2.1 SDK 为 `cjnative`, `aarch64-apple-darwin`）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [S] 自动内存管理（GC）+ 运行时数组越界/溢出检查；抢占式 M:N 用户态轻量线程；词法宏、尾随 lambda、属性与操作符重载支持 EDSL。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [V] 工具链版本：`cjc`/`cjpm` 1.2.1；`cjfmt`/`cjlint`/`cjdb`/`cjcov`/`cjprof`/`LSPServer` 位于 `tools/bin`；激活用 `source ~/sources/cangjie/sdk/cangjie/envsetup.sh`。（证据：`~/sources/cangjie/sdk/cangjie/envsetup.sh`）
- [V] 根包构建与测试已实测：`cjpm build`、`cjpm test`（`std.unittest` 的 `@Test` 宏）。（证据：`docs/context/project-context.md`）
- [S] `stdx.net.http` 提供 HTTP/1.1 与 HTTP/2 的 client/server、WebSocket、HPACK、连接池、Cookie、TLS；是官方扩展库而非预编译 `std`。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/`）
- [S] `std.database.sql` 提供 `Driver`/`DriverManager`/`Connection`/`Statement`/`PreparedStatement`/`ResultSet`/`PooledDatasource`/`Transaction` 抽象（CDBC，对标 JDBC）。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/`）
- [S] `std.net` 提供 socket/DNS/IP 地址；`stdx.net.tls` 提供 TLS。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/、official/cangjie_stdx/src/stdx/net/tls/`）
- [E] `yaml4cj` v1.0.7（cjcov 85.3%，cjc 1.2.0）提供 YAML 编解码；`toml4cj`、`ini4cj` 提供配置格式解析。（证据：`~/sources/cangjie/ecosystem/yaml4cj/README.md`）
- [E] `xml_stream` 提供 StAX 风格 XML 读写（XML 1.0 + 命名空间）；`xml-ffi` 提供 DOM/SAX；`html4cj` 对标 jsoup。（证据：`~/sources/cangjie/ecosystem/xml_stream/README.md`）
- [E] `cjfast_json`、`cjson`、`msgpack4cj`、`cbor4cj`、`protobuf4cj`、`csv4cj` 覆盖主流文本/二进制数据格式。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] 标准库 `std.encoding` 未提供；扩展库 `stdx.encoding`、`stdx.serialization` 提供编码与序列化支持（需单独构建 stdx）。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/`）
- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] `cangjie_runtime/stdlib/libs/std/reflect` 源码包含 `TypeInfo`、`ClassTypeInfo`、`EnumTypeInfo`、`FunctionInfo`、`ModifierInfo` 等运行期反射实现。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/`）
- [V] 官网 1.2.1 mac-aarch64 SDK 预编译 `modules/darwin_aarch64_cjnative/std/` **不含 `std.reflect.cjo`**；`import std.reflect.*` 在本机实测报 `can not find package 'std.reflect'`。运行期反射需自行从 `cangjie_runtime` 源码构建并部署，默认 SDK 不可用。（证据：`~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/`）
- [S] 官方开发指南《动态特性》描述 `TypeInfo.of(a)` / `TypeInfo.of<T>()` 等 API，对应源码版本而非默认预编译 SDK。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |
| `~/sources/cangjie/ecosystem/xml_stream/README.md` |
| `~/sources/cangjie/ecosystem/yaml4cj/README.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/tls/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/` |
| `~/sources/cangjie/sdk/cangjie/envsetup.sh` |
| `~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/05-nop-platform/platform-landscape.md。

## 5. 相关文档

[ai-and-tooling.md](ai-and-tooling.md) · [concurrency-and-transactions.md](concurrency-and-transactions.md) · [data-formats-and-records.md](data-formats-and-records.md) · [hosts-and-runtime.md](hosts-and-runtime.md) · [kernel-core.md](kernel-core.md) · [model-first-and-codegen.md](model-first-and-codegen.md) · [network-and-protocols.md](network-and-protocols.md) · [persistence-and-orm.md](persistence-and-orm.md) · [query-rpc-dto.md](query-rpc-dto.md) · [remaining-modules.md](remaining-modules.md) · [resources-and-cache.md](resources-and-cache.md) · [reusable-modules.md](reusable-modules.md)
