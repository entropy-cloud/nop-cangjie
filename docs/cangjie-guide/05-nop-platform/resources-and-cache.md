# 资源与缓存

> 何时读我：设计 Nop 的 ResourceLoader / 本地缓存。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Nop 的虚拟文件系统与资源加载在 Cangjie 中以 `std.fs` + 显式资源表实现；缓存可选 `disklrucache4cj`、`memorycache`、`kv4cj`。

## 1. 本专题结论与 Cangjie 事实

- [S] `std.fs` 提供 Path/File 读写；`std.env` 读取环境变量与命令行参数。
- [E] `disklrucache4cj` 对标 DiskLruCache；`memorycache` 提供 LRU 内存缓存；`kv4cj` 提供 mmap KV。

### 支撑事实

- [E] `yaml4cj` v1.0.7（cjcov 85.3%，cjc 1.2.0）提供 YAML 编解码；`toml4cj`、`ini4cj` 提供配置格式解析。（证据：`~/sources/cangjie/ecosystem/yaml4cj/README.md`）
- [E] `xml_stream` 提供 StAX 风格 XML 读写（XML 1.0 + 命名空间）；`xml-ffi` 提供 DOM/SAX；`html4cj` 对标 jsoup。（证据：`~/sources/cangjie/ecosystem/xml_stream/README.md`）
- [E] `cjfast_json`、`cjson`、`msgpack4cj`、`cbor4cj`、`protobuf4cj`、`csv4cj` 覆盖主流文本/二进制数据格式。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] 标准库 `std.encoding` 未提供；扩展库 `stdx.encoding`、`stdx.serialization` 提供编码与序列化支持（需单独构建 stdx）。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/`）
- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |
| `~/sources/cangjie/ecosystem/xml_stream/README.md` |
| `~/sources/cangjie/ecosystem/yaml4cj/README.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/05-nop-platform/resources-and-cache.md。

## 5. 相关文档

[ai-and-tooling.md](ai-and-tooling.md) · [concurrency-and-transactions.md](concurrency-and-transactions.md) · [data-formats-and-records.md](data-formats-and-records.md) · [hosts-and-runtime.md](hosts-and-runtime.md) · [kernel-core.md](kernel-core.md) · [model-first-and-codegen.md](model-first-and-codegen.md) · [network-and-protocols.md](network-and-protocols.md) · [persistence-and-orm.md](persistence-and-orm.md) · [platform-landscape.md](platform-landscape.md) · [query-rpc-dto.md](query-rpc-dto.md) · [remaining-modules.md](remaining-modules.md) · [reusable-modules.md](reusable-modules.md)
