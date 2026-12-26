# PostgreSQL CRUD 示例

> 何时读我：验证 CDBC + opengauss-driver 的真实 CRUD 与事务。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

完整示例以 `SqlDesc` 生成参数化 SQL，通过 `Connection`/`PreparedStatement` 执行，并覆盖事务 commit/rollback；真库测试由 `NOP_PG_LIVE_TESTS=1` 门控。

## 1. 本专题结论与 Cangjie 事实

- [S] `std.database.sql` 的 `PreparedStatement` 与 `Transaction` 是示例的 API 基线。
- [E] `opengauss-driver` 与本地 PostgreSQL 的兼容性需按 cjc 1.2.1 + 驱动 release 实测；门控关闭时默认 `cjpm test` 不需要数据库。

### 支撑事实

- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] `std.unittest` 提供 `@Test` / `@TestCase` / `@TestBuilder` / `@Bench` / `@Assert` 宏、mock、属性测试与报告导出。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/unittest/`）
- [V] `import std.unittest.*` + `import std.unittest.testmacro.*` + `@Test func test_x() { @Assert(cond) }` + `cjpm test` 实测通过。（证据：`src/lib/backoff_test.cj`）
- [S] `cjpm test` 支持 `--filter`/`--bench` 等；`cjcov` 统计覆盖率，`cjlint` 静态检查，`cjfmt` 格式化。（证据：`~/sources/cangjie/official/cangjie_tools/cjpm/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/unittest/` |
| `~/sources/cangjie/official/cangjie_tools/cjpm/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/08-web-frameworks/07-pg-crud.md 与 WI7。

## 5. 相关文档

[00-index.md](00-index.md) · [01-ecosystem-matrix.md](01-ecosystem-matrix.md) · [02-server-models.md](02-server-models.md) · [03-data-access.md](03-data-access.md) · [04-graphql-orm-status.md](04-graphql-orm-status.md) · [05-recommended-architecture.md](05-recommended-architecture.md) · [06-minimal-http.md](06-minimal-http.md) · [08-fullstack-notes.md](08-fullstack-notes.md) · [09-graphql-schema.md](09-graphql-schema.md) · [10-graphql-exec.md](10-graphql-exec.md) · [11-closeout.md](11-closeout.md) · [总路由](../index.md)
