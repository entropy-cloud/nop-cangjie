# 服务端并发模型裁决

> 何时读我：选择 Cangjie 服务的线程/连接模型。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 的 M:N 抢占式轻量线程使「每连接一协程」模型可行；`stdx.net.http` 自带协程池与连接池，避免手工管理 OS 线程池。

## 1. 本专题结论与 Cangjie 事实

- [S] `stdx.net.http/coroutine_pool.cj`、`pool.cj`、`http_distributor.cj` 实现连接分发与复用。
- [S] `stdx.actors` 提供串行化状态隔离模型，适合会话/聚合根级并发控制。
- [S] C FFI 的阻塞调用会钉住 native 线程，数据库驱动若基于阻塞 syscall 需评估连接池上限。

### 支撑事实

- [S] Cangjie 线程是 M:N 抢占式用户态轻量线程；`spawn { ... }` 创建线程并返回 `Future<T>`，`Future.get()` 等待结果；`std.sync` 提供 `Mutex`/`ReentrantMutex`/`Condition`/`Atomic*`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] 调用可能阻塞的 foreign 函数会阻塞底层 native 线程，降低 M:N 调度吞吐；IO 边界需谨慎设计。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] `stdx.actors` 提供 Actor 宏与邮箱模型；`std.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/`）
- [V] `spawn { describe(Value.IntVal(42)) }` + `fut.get()` 实测返回 `42`。（证据：`docs/cangjie-guide/03-engineering/async-and-concurrency.md`）
- [S] `stdx.net.http` 提供 HTTP/1.1 与 HTTP/2 的 client/server、WebSocket、HPACK、连接池、Cookie、TLS；是官方扩展库而非预编译 `std`。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/`）
- [S] `std.database.sql` 提供 `Driver`/`DriverManager`/`Connection`/`Statement`/`PreparedStatement`/`ResultSet`/`PooledDatasource`/`Transaction` 抽象（CDBC，对标 JDBC）。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/`）
- [S] `std.net` 提供 socket/DNS/IP 地址；`stdx.net.tls` 提供 TLS。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/、official/cangjie_stdx/src/stdx/net/tls/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/tls/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/08-web-frameworks/02-server-models.md。

## 5. 相关文档

[00-index.md](00-index.md) · [01-ecosystem-matrix.md](01-ecosystem-matrix.md) · [03-data-access.md](03-data-access.md) · [04-graphql-orm-status.md](04-graphql-orm-status.md) · [05-recommended-architecture.md](05-recommended-architecture.md) · [06-minimal-http.md](06-minimal-http.md) · [07-pg-crud.md](07-pg-crud.md) · [08-fullstack-notes.md](08-fullstack-notes.md) · [09-graphql-schema.md](09-graphql-schema.md) · [10-graphql-exec.md](10-graphql-exec.md) · [11-closeout.md](11-closeout.md) · [总路由](../index.md)
