# TypeScript/React 到 Cangjie 移植

> 何时读我：评估 nop-chaos-flux 前端内核的 Cangjie 化路径。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

React 渲染层仍以 TS/ArkTS 为主；Cangjie 承接纯逻辑内核、状态模型与表达式编译器，通过 JSON/C FFI/WASM 边界与 UI 通信。

## 1. 本专题结论与 Cangjie 事实

- [S] `stdx.net.http` 的 WebSocket 与 HTTP server 可作为内核宿主服务；`std.interop.arkts` 面向鸿蒙 ArkTS 互操作。
- [S] `cangjie_multiplatform_interop/objc` 与 `java` 覆盖 iOS/Android 宿主集成；CJNative 可直接产出平台静态库。
- [U] Cangjie 到 wasm 的官方目标尚未在 1.2.1 SDK 验证；浏览器端内核仍建议 TS 或 WASM 外部工具链。

### 支撑事实

- [S] C 互操作：`foreign func foo(...)` 声明 + `@C` 注解 + `inout`/`CPointer<T>`，由 `[ffi.c]` 配置链接库；支持回调与 C 头文件绑定生成工具 `cjbind`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/FFI/cangjie-c.md`）
- [S] 多平台互操作仓库 `cangjie_multiplatform_interop` 提供 Java（JNI/CJVM）与 Objective-C（iOS）桥接；`std.interop.arkts` 面向鸿蒙 ArkTS。（证据：`~/sources/cangjie/official/cangjie_multiplatform_interop/`）
- [S] 跨平台 CJMP 使用 `--common-part-cjo`/`--output-type=chir` 生成公共 CHIR 层，再按平台分别编译。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/multiplatform/common_platform.md`）
- [S] `stdx.net.http` 提供 HTTP/1.1 与 HTTP/2 的 client/server、WebSocket、HPACK、连接池、Cookie、TLS；是官方扩展库而非预编译 `std`。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/`）
- [S] `std.database.sql` 提供 `Driver`/`DriverManager`/`Connection`/`Statement`/`PreparedStatement`/`ResultSet`/`PooledDatasource`/`Transaction` 抽象（CDBC，对标 JDBC）。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/`）
- [S] `std.net` 提供 socket/DNS/IP 地址；`stdx.net.tls` 提供 TLS。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/、official/cangjie_stdx/src/stdx/net/tls/`）
- [S] `cangjie_runtime/runtime` 提供 GC、线程调度、异常展开、反射运行时与 C API；标准库在 `cangjie_runtime/stdlib/libs/std`。（证据：`~/sources/cangjie/official/cangjie_runtime/README_zh.md`）
- [S] 编译器管线：词法 → 语法 → 宏展开 → 语义分析 → CHIR 生成与优化 → LLVM IR → 目标机器码；支持 Windows/Linux/macOS(x64/arm64) 与 ohos-aarch64 交叉编译。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `cangjie_build` 给出 Linux/macOS/OHOS/Android/Windows 交叉编译与 SDK 集成构建指南。（证据：`~/sources/cangjie/official/cangjie_build/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_build/` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/FFI/cangjie-c.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/multiplatform/common_platform.md` |
| `~/sources/cangjie/official/cangjie_multiplatform_interop/` |
| `~/sources/cangjie/official/cangjie_runtime/README_zh.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/tls/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/04-porting/ts-react-to-cangjie.md。

## 5. 相关文档

[java-to-cangjie.md](java-to-cangjie.md) · [nop-xlang-flux-mapping.md](nop-xlang-flux-mapping.md) · [总路由](../index.md)
