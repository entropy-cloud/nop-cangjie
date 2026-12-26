# 异步与并发

> 何时读我：设计 Nop 的并发事务、 Actor 与后台任务。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 采用 M:N 抢占式用户态轻量线程；`spawn` + `Future.get()` 是基础并发原语，`std.sync` 提供锁与原子量，`stdx.actors` 提供 Actor 邮箱。

## 1. 本专题结论与 Cangjie 事实

- [S] 当前实现是 M:N 模型：多个 Cangjie 线程由 native 线程调度；阻塞型 foreign 调用会钉住 native 线程，降低吞吐。
- [V] `spawn { ... }` 返回 `Future<T>`，`fut.get()` 同步等待结果，已在综合探针中实测。
- [S] `std.sync` 含 `Mutex`/`ReentrantMutex`/`Condition`/`Atomic*`；`std.concurrent` 提供并发集合；`stdx.actors` 为实验性 Actor 框架。

### 支撑事实

- [S] Cangjie 线程是 M:N 抢占式用户态轻量线程；`spawn { ... }` 创建线程并返回 `Future<T>`，`Future.get()` 等待结果；`std.sync` 提供 `Mutex`/`ReentrantMutex`/`Condition`/`Atomic*`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] 调用可能阻塞的 foreign 函数会阻塞底层 native 线程，降低 M:N 调度吞吐；IO 边界需谨慎设计。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] `stdx.actors` 提供 Actor 宏与邮箱模型；`std.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/`）
- [V] `spawn { describe(Value.IntVal(42)) }` + `fut.get()` 实测返回 `42`。（证据：`docs/cangjie-guide/03-engineering/async-and-concurrency.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Java Thread / ExecutorService` | `spawn + Future / stdx.actors` |
| `synchronized / ReentrantLock` | `std.sync.Mutex / ReentrantMutex` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/03-engineering/async-and-concurrency.md（MoonBit 无 async/await，Cangjie 有轻量线程）。

## 5. 相关文档

[debugging.md](debugging.md) · [ffi-and-backends.md](ffi-and-backends.md) · [packages-and-build.md](packages-and-build.md) · [performance.md](performance.md) · [publishing.md](publishing.md) · [testing.md](testing.md) · [总路由](../index.md)
