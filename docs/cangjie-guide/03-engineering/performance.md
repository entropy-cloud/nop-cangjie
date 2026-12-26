# 性能与内存

> 何时读我：评估 GC、数值计算与并发吞吐。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

CJNative 直接生成原生机器码，配合 LLVM 优化与用户态轻量线程；实验性 local mode 可降低短生命周期对象对 GC 堆的峰值压力。

## 1. 本专题结论与 Cangjie 事实

- [S] 编译器管线：CHIR 高层 IR → 优化 → LLVM IR → 机器码，支持 `--opt-level` 等选项（见 `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/Appendix/compile_options.md`）。
- [S] local mode 将不逃逸对象分配在函数专属 local region，函数返回即整块释放；当前为实验特性，默认关闭且与 CJMP/增量编译/mock 互斥。
- [S] FFI 边界的阻塞调用会占用 native 线程，高并发 IO 建议使用 `stdx.net.http` 的原生协程池或异步接口。

### 支撑事实

- [S] `cangjie_runtime/runtime` 提供 GC、线程调度、异常展开、反射运行时与 C API；标准库在 `cangjie_runtime/stdlib/libs/std`。（证据：`~/sources/cangjie/official/cangjie_runtime/README_zh.md`）
- [S] 编译器管线：词法 → 语法 → 宏展开 → 语义分析 → CHIR 生成与优化 → LLVM IR → 目标机器码；支持 Windows/Linux/macOS(x64/arm64) 与 ohos-aarch64 交叉编译。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `cangjie_build` 给出 Linux/macOS/OHOS/Android/Windows 交叉编译与 SDK 集成构建指南。（证据：`~/sources/cangjie/official/cangjie_build/`）
- [S] Cangjie 线程是 M:N 抢占式用户态轻量线程；`spawn { ... }` 创建线程并返回 `Future<T>`，`Future.get()` 等待结果；`std.sync` 提供 `Mutex`/`ReentrantMutex`/`Condition`/`Atomic*`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] 调用可能阻塞的 foreign 函数会阻塞底层 native 线程，降低 M:N 调度吞吐；IO 边界需谨慎设计。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] `stdx.actors` 提供 Actor 宏与邮箱模型；`std.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/`）
- [V] `spawn { describe(Value.IntVal(42)) }` + `fut.get()` 实测返回 `42`。（证据：`docs/cangjie-guide/03-engineering/async-and-concurrency.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_build/` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md` |
| `~/sources/cangjie/official/cangjie_runtime/README_zh.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/03-engineering/performance.md。

## 5. 相关文档

[async-and-concurrency.md](async-and-concurrency.md) · [debugging.md](debugging.md) · [ffi-and-backends.md](ffi-and-backends.md) · [packages-and-build.md](packages-and-build.md) · [publishing.md](publishing.md) · [testing.md](testing.md) · [总路由](../index.md)
