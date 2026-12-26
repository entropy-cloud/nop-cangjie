# 并发与事务边界

> 何时读我：评估 Nop 事务管理器与并发集合的 Cangjie 化。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 的 M:N 轻量线程与 CDBC 事务显著降低 MoonBit 侧「无原生线程 + 无 JDBC」的迁移阻力，但阻塞型 FFI 与跨资源事务仍是主要风险。

## 1. 本专题结论与 Cangjie 事实

- [S] `std.database.sql.Transaction` 提供 commit/rollback；`spawn`/`Future` 与 `std.sync` 提供内存并发原语。
- [S] 阻塞 foreign 调用会钉住 native 线程；涉及 IO 的 C FFI 应封装为非阻塞或独立线程池执行。
- [V] `examples/prototypes/porting_verify/concurrency_tx` 对齐验证向量。

### 支撑事实

- [S] Cangjie 线程是 M:N 抢占式用户态轻量线程；`spawn { ... }` 创建线程并返回 `Future<T>`，`Future.get()` 等待结果；`std.sync` 提供 `Mutex`/`ReentrantMutex`/`Condition`/`Atomic*`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] 调用可能阻塞的 foreign 函数会阻塞底层 native 线程，降低 M:N 调度吞吐；IO 边界需谨慎设计。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] `stdx.actors` 提供 Actor 宏与邮箱模型；`std.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/`）
- [V] `spawn { describe(Value.IntVal(42)) }` + `fut.get()` 实测返回 `42`。（证据：`docs/cangjie-guide/03-engineering/async-and-concurrency.md`）
- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Java ThreadPool / TransactionTemplate` | `spawn + Future / 显式 CDBC Transaction` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../04-concurrency-and-transactions.md。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [01-error-model.md](01-error-model.md) · [02-no-reflection.md](02-no-reflection.md) · [03-value-and-numeric-model.md](03-value-and-numeric-model.md) · [05-persistence-boundary.md](05-persistence-boundary.md) · [06-language-frontend.md](06-language-frontend.md) · [07-serialization-and-resources.md](07-serialization-and-resources.md) · [README.md](README.md) · [总路由](../index.md)
