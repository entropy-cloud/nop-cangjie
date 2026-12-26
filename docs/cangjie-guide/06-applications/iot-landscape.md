# IoT 应用迁移画像

> 何时读我：评估 nop-app-iot 在 Cangjie 中的迁移面。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

IoT 的 MQTT 协议编解码、时序聚合与 CEP 规则影子在 Cangjie 中以纯编解码器 + 查询计划 + 规则求值实现；边缘设备可借助 CJNative 原生二进制。

## 1. 本专题结论与 Cangjie 事实

- [E] `mqtt4cj` 提供 MQTT 客户端；`hyperion` 提供 TCP 框架；`quartz4cj` 提供调度。
- [V] `examples/prototypes/mqtt_codec` 与 `ts_query` 给出帧编解码与分桶/最新值查询原型。

### 支撑事实

- [S] C 互操作：`foreign func foo(...)` 声明 + `@C` 注解 + `inout`/`CPointer<T>`，由 `[ffi.c]` 配置链接库；支持回调与 C 头文件绑定生成工具 `cjbind`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/FFI/cangjie-c.md`）
- [S] 多平台互操作仓库 `cangjie_multiplatform_interop` 提供 Java（JNI/CJVM）与 Objective-C（iOS）桥接；`std.interop.arkts` 面向鸿蒙 ArkTS。（证据：`~/sources/cangjie/official/cangjie_multiplatform_interop/`）
- [S] 跨平台 CJMP 使用 `--common-part-cjo`/`--output-type=chir` 生成公共 CHIR 层，再按平台分别编译。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/multiplatform/common_platform.md`）
- [S] Cangjie 线程是 M:N 抢占式用户态轻量线程；`spawn { ... }` 创建线程并返回 `Future<T>`，`Future.get()` 等待结果；`std.sync` 提供 `Mutex`/`ReentrantMutex`/`Condition`/`Atomic*`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] 调用可能阻塞的 foreign 函数会阻塞底层 native 线程，降低 M:N 调度吞吐；IO 边界需谨慎设计。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md`）
- [S] `stdx.actors` 提供 Actor 宏与邮箱模型；`std.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/`）
- [V] `spawn { describe(Value.IntVal(42)) }` + `fut.get()` 实测返回 `42`。（证据：`docs/cangjie-guide/03-engineering/async-and-concurrency.md`）
- [E] `j2cj`（Cangjie-SIG）是基于 AST 转换的 Java→Cangjie 源码转换工具，支持自定义 API 映射与 IDEA 插件，产出需人工复核。（证据：`~/sources/cangjie/extra/j2cj/README.md`）
- [E] `cjbind` 自动生成 C 头文件到 Cangjie FFI 声明；`cli-cj` v0.4.1 提供声明式 CLI 子命令/参数/帮助生成。（证据：`~/sources/cangjie/ecosystem/cjbind/README.md、extra/cli-cj/README.md`）
- [E] `CangjieMagic` 是基于 Cangjie 的 LLM Agent DSL，支持 MCP、Agent DSL 与任务规划；`quartz4cj` 对标 Quartz、`log-cj` 对标 logback、`eventbus4cj` 对标 GreenRobot EventBus。（证据：`~/sources/cangjie/extra/CangjieMagic/README.md、ecosystem/TPC-Resource/TPC-Compare.md`）
- [E] TPC-Resource 收录 149 个组件 URL；TPC-Compare 给出仓颉库与 Android/HarmonyOS 三方库的对标表。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md、ecosystem/TPC-Resource/TPC-Compare.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/TPC-Resource/TPC-Compare.md` |
| `~/sources/cangjie/ecosystem/cjbind/README.md` |
| `~/sources/cangjie/extra/cli-cj/README.md` |
| `~/sources/cangjie/extra/CangjieMagic/README.md` |
| `~/sources/cangjie/ecosystem/TPC-Resource/TPC-Compare.md` |
| `~/sources/cangjie/extra/j2cj/README.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/FFI/cangjie-c.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/concurrency/concurrency_overview.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/multiplatform/common_platform.md` |
| `~/sources/cangjie/official/cangjie_multiplatform_interop/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/actors/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/06-applications/iot-landscape.md。

## 5. 相关文档

[app-project-common.md](app-project-common.md) · [biz-domain-idioms.md](biz-domain-idioms.md) · [erp-landscape.md](erp-landscape.md) · [frontend-rendering.md](frontend-rendering.md) · [总路由](../index.md)
