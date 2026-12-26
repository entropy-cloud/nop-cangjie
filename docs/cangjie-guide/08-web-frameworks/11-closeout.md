# Web 框架调研收口

> 何时读我：汇总 11 项工作的裁决与后续提升边界。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

结论：Cangjie 服务端 Web 能力以 `stdx.net.http` + `std.database.sql`/`opengauss-driver` 为主，GraphQL/ORM 需自建；11 项工作与 nop-moonbit 一一对应完成。

## 1. 本专题结论与 Cangjie 事实

- [V] 全部 11 项文档与对应示例/原型已落地；真库测试与外部 stdx 构建仍按 env gate 执行。
- [S] 后续 `nop-first-batch` 将 `graphql_schema`、`graphql_exec`、`postgres` 提升为正式 module。

### 支撑事实

- [S] `stdx.net.http` 提供 HTTP/1.1 与 HTTP/2 的 client/server、WebSocket、HPACK、连接池、Cookie、TLS；是官方扩展库而非预编译 `std`。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/`）
- [S] `std.database.sql` 提供 `Driver`/`DriverManager`/`Connection`/`Statement`/`PreparedStatement`/`ResultSet`/`PooledDatasource`/`Transaction` 抽象（CDBC，对标 JDBC）。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/`）
- [S] `std.net` 提供 socket/DNS/IP 地址；`stdx.net.tls` 提供 TLS。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/、official/cangjie_stdx/src/stdx/net/tls/`）
- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/tls/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/08-web-frameworks/11-closeout.md 与 WI11。

## 5. 相关文档

[00-index.md](00-index.md) · [01-ecosystem-matrix.md](01-ecosystem-matrix.md) · [02-server-models.md](02-server-models.md) · [03-data-access.md](03-data-access.md) · [04-graphql-orm-status.md](04-graphql-orm-status.md) · [05-recommended-architecture.md](05-recommended-architecture.md) · [06-minimal-http.md](06-minimal-http.md) · [07-pg-crud.md](07-pg-crud.md) · [08-fullstack-notes.md](08-fullstack-notes.md) · [09-graphql-schema.md](09-graphql-schema.md) · [10-graphql-exec.md](10-graphql-exec.md) · [总路由](../index.md)
