# 数据访问深读

> 何时读我：阅读 CDBC 与 opengauss-driver 的真实 API 边界。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

`std.database.sql` 抽象 Driver/Connection/Statement/ResultSet/Transaction；具体驱动以 `opengauss-driver` 落地 PostgreSQL 协议与连接池。

## 1. 本专题结论与 Cangjie 事实

- [S] `std.database.sql/driver_manager.cj`、`pooled_datasource.cj`、`statement.cj` 给出抽象接口。
- [E] `opengauss-driver` 包含 Proto3/Pgconn/Driver/Sqlpool 四层，源码位于 `ecosystem/opengauss-driver/`。
- [S] 参数化查询必须使用 `PreparedStatement` 以防 SQL 注入；EQL 生成的 `SqlDesc` 只产出参数化语句。

### 支撑事实

- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/opengauss-driver/` |
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/08-web-frameworks/03-data-access.md。

## 5. 相关文档

[00-index.md](00-index.md) · [01-ecosystem-matrix.md](01-ecosystem-matrix.md) · [02-server-models.md](02-server-models.md) · [04-graphql-orm-status.md](04-graphql-orm-status.md) · [05-recommended-architecture.md](05-recommended-architecture.md) · [06-minimal-http.md](06-minimal-http.md) · [07-pg-crud.md](07-pg-crud.md) · [08-fullstack-notes.md](08-fullstack-notes.md) · [09-graphql-schema.md](09-graphql-schema.md) · [10-graphql-exec.md](10-graphql-exec.md) · [11-closeout.md](11-closeout.md) · [总路由](../index.md)
