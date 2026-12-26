# GraphQL 与 ORM 现状裁决

> 何时读我：判断 Cangjie 生态是否已有可直接复用的 GraphQL/ORM。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

截至本次调研，TPC-Resource 与官方仓库中没有成熟的 GraphQL 执行器或通用服务端 ORM；`dataORM4cj` 面向 OHOS 端侧；因此 Nop 的 GraphQL/ORM 需在 Cangjie 中自建或由 Java 宿主提供。

## 1. 本专题结论与 Cangjie 事实

- [E] TPC-Resource 149 个组件中无 GraphQL schema/executor 条目；`sqlsharp` 等社区库非官方 TPC 基线。
- [V] `examples/web/graphql_schema` 与 `examples/web/graphql_exec` 提供 SDL 子集与 executor 原型，对应 nop-moonbit 的 WI9/WI16。

### 支撑事实

- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `yaml4cj` v1.0.7（cjcov 85.3%，cjc 1.2.0）提供 YAML 编解码；`toml4cj`、`ini4cj` 提供配置格式解析。（证据：`~/sources/cangjie/ecosystem/yaml4cj/README.md`）
- [E] `xml_stream` 提供 StAX 风格 XML 读写（XML 1.0 + 命名空间）；`xml-ffi` 提供 DOM/SAX；`html4cj` 对标 jsoup。（证据：`~/sources/cangjie/ecosystem/xml_stream/README.md`）
- [E] `cjfast_json`、`cjson`、`msgpack4cj`、`cbor4cj`、`protobuf4cj`、`csv4cj` 覆盖主流文本/二进制数据格式。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] 标准库 `std.encoding` 未提供；扩展库 `stdx.encoding`、`stdx.serialization` 提供编码与序列化支持（需单独构建 stdx）。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/`）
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
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |
| `~/sources/cangjie/ecosystem/xml_stream/README.md` |
| `~/sources/cangjie/ecosystem/yaml4cj/README.md` |
| `~/sources/cangjie/extra/CangjieMagic/README.md` |
| `~/sources/cangjie/ecosystem/TPC-Resource/TPC-Compare.md` |
| `~/sources/cangjie/extra/j2cj/README.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md。

## 5. 相关文档

[00-index.md](00-index.md) · [01-ecosystem-matrix.md](01-ecosystem-matrix.md) · [02-server-models.md](02-server-models.md) · [03-data-access.md](03-data-access.md) · [05-recommended-architecture.md](05-recommended-architecture.md) · [06-minimal-http.md](06-minimal-http.md) · [07-pg-crud.md](07-pg-crud.md) · [08-fullstack-notes.md](08-fullstack-notes.md) · [09-graphql-schema.md](09-graphql-schema.md) · [10-graphql-exec.md](10-graphql-exec.md) · [11-closeout.md](11-closeout.md) · [总路由](../index.md)
