# Web/数据库生态矩阵

> 何时读我：为 Cangjie Web 服务选依赖时查本页。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

与 MoonBit 生态相比，Cangjie 在服务端能力上显著更强：官方 `stdx.net.http` 提供完整 HTTP/1.1、HTTP/2、WebSocket 与 TLS，`std.database.sql` 提供 CDBC，TPC 提供多款驱动与框架。

## 1. 本专题结论与 Cangjie 事实

- [S] **HTTP 服务端/客户端**：`stdx.net.http`（HTTP/1.1 + HTTP/2 + WebSocket + HPACK + 连接池）；TPC `httpclient4cj` v1.0.10（对标 OkHttp，覆盖率 85.0%）；`hyperion`（TCP 框架）；`rpc4cj`（HTTP/2 + Protobuf RPC）；`eventsource4cj`（SSE）。
- [S] **数据库**：`std.database.sql` CDBC；`opengauss-driver`（PostgreSQL/openGauss，纯仓颉）；`mysqlclient-ffi`；`redis-sdk`（RESP2/3 + 哨兵/集群）；`odbc4cj`；`dataORM4cj`（OHOS 端侧 ORM）。
- [S] **模板/配置/日志**：`cjmustache`、`yaml4cj`、`toml4cj`、`xml_stream`、`cjfast_json`、`log-cj`、`syslog4cj`。
- [E] **TLS/安全**：`stdx.net.tls`、`crypto-ffi`、`jwt4cj`、`oauth4cj`、`pkcs4cj`、`hicrypto`。
- [V] 注意：`stdx` 不在 1.2.1 预编译 SDK 中；`stdx.net.http` 需从 `cangjie_stdx` 构建并作为 path 依赖接入，而 `std.database.sql` 已随 SDK 预编译。

### 支撑事实

- [S] `stdx.net.http` 提供 HTTP/1.1 与 HTTP/2 的 client/server、WebSocket、HPACK、连接池、Cookie、TLS；是官方扩展库而非预编译 `std`。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/`）
- [S] `std.database.sql` 提供 `Driver`/`DriverManager`/`Connection`/`Statement`/`PreparedStatement`/`ResultSet`/`PooledDatasource`/`Transaction` 抽象（CDBC，对标 JDBC）。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/`）
- [S] `std.net` 提供 socket/DNS/IP 地址；`stdx.net.tls` 提供 TLS。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/、official/cangjie_stdx/src/stdx/net/tls/`）
- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `yaml4cj` v1.0.7（cjcov 85.3%，cjc 1.2.0）提供 YAML 编解码；`toml4cj`、`ini4cj` 提供配置格式解析。（证据：`~/sources/cangjie/ecosystem/yaml4cj/README.md`）
- [E] `xml_stream` 提供 StAX 风格 XML 读写（XML 1.0 + 命名空间）；`xml-ffi` 提供 DOM/SAX；`html4cj` 对标 jsoup。（证据：`~/sources/cangjie/ecosystem/xml_stream/README.md`）
- [E] `cjfast_json`、`cjson`、`msgpack4cj`、`cbor4cj`、`protobuf4cj`、`csv4cj` 覆盖主流文本/二进制数据格式。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] 标准库 `std.encoding` 未提供；扩展库 `stdx.encoding`、`stdx.serialization` 提供编码与序列化支持（需单独构建 stdx）。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |
| `~/sources/cangjie/ecosystem/xml_stream/README.md` |
| `~/sources/cangjie/ecosystem/yaml4cj/README.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/tls/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/encoding/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Spring Boot / Tomcat` | `stdx.net.http Server + 显式路由` |
| `OkHttp` | `stdx.net.http Client / httpclient4cj` |
| `JDBC + HikariCP` | `std.database.sql + opengauss-driver + PooledDatasource` |
| `MyBatis / JPA` | `SqlDesc + CDBC 显式映射 / 生成式 DAO` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/08-web-frameworks/01-ecosystem-matrix.md；结论基于 stdx 与 TPC-Resource 源码实测。

## 5. 相关文档

[00-index.md](00-index.md) · [02-server-models.md](02-server-models.md) · [03-data-access.md](03-data-access.md) · [04-graphql-orm-status.md](04-graphql-orm-status.md) · [05-recommended-architecture.md](05-recommended-architecture.md) · [06-minimal-http.md](06-minimal-http.md) · [07-pg-crud.md](07-pg-crud.md) · [08-fullstack-notes.md](08-fullstack-notes.md) · [09-graphql-schema.md](09-graphql-schema.md) · [10-graphql-exec.md](10-graphql-exec.md) · [11-closeout.md](11-closeout.md) · [总路由](../index.md)
