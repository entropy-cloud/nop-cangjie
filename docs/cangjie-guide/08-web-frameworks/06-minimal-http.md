# 最小 HTTP 服务示例

> 何时读我：跑通一个不依赖数据库的 Cangjie HTTP 服务骨架。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

路由表以 `HashMap<String, (HttpRequest) -> HttpResponse>` 表达，请求分发与响应序列化先验纯逻辑，再接入 `stdx.net.http` 的 Server。

## 1. 本专题结论与 Cangjie 事实

- [V] `examples/web/minimal_http` 提供路由与处理器的可测试最小内核；`cjpm test` 覆盖路由分派。
- [S] 真正监听端口的示例需要把 `stdx` 作为 path 依赖构建，见 `docs/cangjie-guide/08-web-frameworks/05-recommended-architecture.md`。

### 支撑事实

- [S] `stdx.net.http` 提供 HTTP/1.1 与 HTTP/2 的 client/server、WebSocket、HPACK、连接池、Cookie、TLS；是官方扩展库而非预编译 `std`。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/`）
- [S] `std.database.sql` 提供 `Driver`/`DriverManager`/`Connection`/`Statement`/`PreparedStatement`/`ResultSet`/`PooledDatasource`/`Transaction` 抽象（CDBC，对标 JDBC）。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/`）
- [S] `std.net` 提供 socket/DNS/IP 地址；`stdx.net.tls` 提供 TLS。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/、official/cangjie_stdx/src/stdx/net/tls/`）
- [S] `std.unittest` 提供 `@Test` / `@TestCase` / `@TestBuilder` / `@Bench` / `@Assert` 宏、mock、属性测试与报告导出。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/unittest/`）
- [V] `import std.unittest.*` + `import std.unittest.testmacro.*` + `@Test func test_x() { @Assert(cond) }` + `cjpm test` 实测通过。（证据：`src/lib/backoff_test.cj`）
- [S] `cjpm test` 支持 `--filter`/`--bench` 等；`cjcov` 统计覆盖率，`cjlint` 静态检查，`cjfmt` 格式化。（证据：`~/sources/cangjie/official/cangjie_tools/cjpm/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/tls/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/unittest/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/` |
| `~/sources/cangjie/official/cangjie_tools/cjpm/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/08-web-frameworks/06-minimal-http.md 与 WI6。

## 5. 相关文档

[00-index.md](00-index.md) · [01-ecosystem-matrix.md](01-ecosystem-matrix.md) · [02-server-models.md](02-server-models.md) · [03-data-access.md](03-data-access.md) · [04-graphql-orm-status.md](04-graphql-orm-status.md) · [05-recommended-architecture.md](05-recommended-architecture.md) · [07-pg-crud.md](07-pg-crud.md) · [08-fullstack-notes.md](08-fullstack-notes.md) · [09-graphql-schema.md](09-graphql-schema.md) · [10-graphql-exec.md](10-graphql-exec.md) · [11-closeout.md](11-closeout.md) · [总路由](../index.md)
