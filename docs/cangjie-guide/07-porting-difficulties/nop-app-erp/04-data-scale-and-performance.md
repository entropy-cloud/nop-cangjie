# 数据规模与性能

> 何时读我：评估大批量凭证/库存计算的吞吐与内存。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

CJNative 原生性能结合 `ArrayList` 批处理与 CDBC 流式查询；实验性 local mode 可降低中间对象 GC 峰值（需自担实验特性风险）。

## 1. 本专题结论与 Cangjie 事实

- [S] `std.database.sql.ResultSet` 支持流式读取；`PooledDatasource` 复用连接。
- [V] `examples/prototypes/porting_verify/data_scale` 对齐验证向量。

### 支撑事实

- [S] `cangjie_runtime/runtime` 提供 GC、线程调度、异常展开、反射运行时与 C API；标准库在 `cangjie_runtime/stdlib/libs/std`。（证据：`~/sources/cangjie/official/cangjie_runtime/README_zh.md`）
- [S] 编译器管线：词法 → 语法 → 宏展开 → 语义分析 → CHIR 生成与优化 → LLVM IR → 目标机器码；支持 Windows/Linux/macOS(x64/arm64) 与 ohos-aarch64 交叉编译。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `cangjie_build` 给出 Linux/macOS/OHOS/Android/Windows 交叉编译与 SDK 集成构建指南。（证据：`~/sources/cangjie/official/cangjie_build/`）
- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] Cangjie 线程是 M:N 抢占式用户态轻量线程；`spawn { ... }` 创建线程并返回 `Future<T>`，`Future.get()` 等待结果；`std.sync` 提供 `Mutex`/`ReentrantMutex`/`Condition`/`Atomic*`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] 调用可能阻塞的 foreign 函数会阻塞底层 native 线程，降低 M:N 调度吞吐；IO 边界需谨慎设计。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] `stdx.actors` 提供 Actor 宏与邮箱模型；`std.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/`）
- [V] `spawn { describe(Value.IntVal(42)) }` + `fut.get()` 实测返回 `42`。（证据：`docs/cangjie-guide/03-engineering/async-and-concurrency.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |
| `~/sources/cangjie/official/cangjie_build/` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md` |
| `~/sources/cangjie/official/cangjie_runtime/README_zh.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../04-data-scale-and-performance.md。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [01-domain-model-and-delta.md](01-domain-model-and-delta.md) · [02-voucher-cost-inventory.md](02-voucher-cost-inventory.md) · [03-state-machine-and-auth.md](03-state-machine-and-auth.md) · [README.md](README.md) · [总路由](../index.md)
