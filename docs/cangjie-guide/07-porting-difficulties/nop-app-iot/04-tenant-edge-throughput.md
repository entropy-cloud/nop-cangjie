# 租户与边缘吞吐

> 何时读我：评估多租户隔离与边缘节点高并发采集。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

CJNative 原生二进制适合边缘部署；轻量线程处理并发连接，`std.sync` 与并发集合维护租户隔离，阻塞型 FFI 需隔离到专用线程池。

## 1. 本专题结论与 Cangjie 事实

- [S] M:N 调度对阻塞 foreign 调用敏感，边缘 IO 驱动优先使用 Cangjie 原生 socket 或 `stdx.net.http`。
- [V] `examples/prototypes/porting_verify/tenant_edge` 对齐验证向量。

### 支撑事实

- [S] Cangjie 线程是 M:N 抢占式用户态轻量线程；`spawn { ... }` 创建线程并返回 `Future<T>`，`Future.get()` 等待结果；`std.sync` 提供 `Mutex`/`ReentrantMutex`/`Condition`/`Atomic*`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] 调用可能阻塞的 foreign 函数会阻塞底层 native 线程，降低 M:N 调度吞吐；IO 边界需谨慎设计。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] `stdx.actors` 提供 Actor 宏与邮箱模型；`std.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/`）
- [V] `spawn { describe(Value.IntVal(42)) }` + `fut.get()` 实测返回 `42`。（证据：`docs/cangjie-guide/03-engineering/async-and-concurrency.md`）
- [S] `cangjie_runtime/runtime` 提供 GC、线程调度、异常展开、反射运行时与 C API；标准库在 `cangjie_runtime/stdlib/libs/std`。（证据：`~/sources/cangjie/official/cangjie_runtime/README_zh.md`）
- [S] 编译器管线：词法 → 语法 → 宏展开 → 语义分析 → CHIR 生成与优化 → LLVM IR → 目标机器码；支持 Windows/Linux/macOS(x64/arm64) 与 ohos-aarch64 交叉编译。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `cangjie_build` 给出 Linux/macOS/OHOS/Android/Windows 交叉编译与 SDK 集成构建指南。（证据：`~/sources/cangjie/official/cangjie_build/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_build/` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md` |
| `~/sources/cangjie/official/cangjie_runtime/README_zh.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../04-tenant-edge-throughput.md。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [01-protocol-parsing.md](01-protocol-parsing.md) · [02-time-series.md](02-time-series.md) · [03-cep-rule-shadow.md](03-cep-rule-shadow.md) · [README.md](README.md) · [总路由](../index.md)
