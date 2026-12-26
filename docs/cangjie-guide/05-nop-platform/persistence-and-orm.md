# 持久化与 ORM

> 何时读我：设计 Nop DAO / SQL / EQL 到 Cangjie 的落点。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

`std.database.sql` 提供 CDBC（对标 JDBC）；`opengauss-driver` 为纯仓颉 PostgreSQL/openGauss 驱动；EQL 子集可编译为参数化 SQL 并经 CDBC 执行。

## 1. 本专题结论与 Cangjie 事实

- [S] `std.database.sql` 定义 `Driver`、`DriverManager`、`Connection`、`Statement`、`PreparedStatement`、`ResultSet`、`Transaction`、`PooledDatasource`。
- [E] `opengauss-driver` v1.0.2 含 Proto3/Pgconn/Driver/Sqlpool；`mysqlclient-ffi` 与 `odbc4cj` 覆盖其他数据库。
- [E] `dataORM4cj` 面向 OHOS 端侧；服务端 Nop ORM 建议自建元数据映射层而非直接依赖端侧 ORM。
- [V] `examples/prototypes/eql_subset` 给出 EQL → SqlDesc → SQL 的编译链原型。

### 支撑事实

- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] `stdx.net.http` 提供 HTTP/1.1 与 HTTP/2 的 client/server、WebSocket、HPACK、连接池、Cookie、TLS；是官方扩展库而非预编译 `std`。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/`）
- [S] `std.database.sql` 提供 `Driver`/`DriverManager`/`Connection`/`Statement`/`PreparedStatement`/`ResultSet`/`PooledDatasource`/`Transaction` 抽象（CDBC，对标 JDBC）。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/`）
- [S] `std.net` 提供 socket/DNS/IP 地址；`stdx.net.tls` 提供 TLS。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/、official/cangjie_stdx/src/stdx/net/tls/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/tls/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `JDBC + MyBatis` | `std.database.sql (CDBC) + 显式 SqlDesc 映射` |
| `Hibernate` | `元模型驱动代码生成 + CDBC` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/05-nop-platform/persistence-and-orm.md。

## 5. 相关文档

[ai-and-tooling.md](ai-and-tooling.md) · [concurrency-and-transactions.md](concurrency-and-transactions.md) · [data-formats-and-records.md](data-formats-and-records.md) · [hosts-and-runtime.md](hosts-and-runtime.md) · [kernel-core.md](kernel-core.md) · [model-first-and-codegen.md](model-first-and-codegen.md) · [network-and-protocols.md](network-and-protocols.md) · [platform-landscape.md](platform-landscape.md) · [query-rpc-dto.md](query-rpc-dto.md) · [remaining-modules.md](remaining-modules.md) · [resources-and-cache.md](resources-and-cache.md) · [reusable-modules.md](reusable-modules.md)
