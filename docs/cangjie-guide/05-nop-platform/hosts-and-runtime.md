# 宿主与运行时

> 何时读我：确定 Cangjie Nop 服务的部署形态与宿主边界。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

CJNative 产出自包含原生可执行/动态库；服务端可直接监听端口，也可作为静态库嵌入 Java/ArkTS/C++ 宿主。

## 1. 本专题结论与 Cangjie 事实

- [S] `official/cangjie_build` 提供 Linux/macOS/OHOS/Android/Windows 的构建与交叉编译指导。
- [S] `runtime_deploy.md` 说明运行期动态库依赖与部署目录布局。
- [S] `cangjie_multiplatform_interop` 支撑嵌入 Java/Objective-C 宿主。

### 支撑事实

- [S] `cangjie_runtime/runtime` 提供 GC、线程调度、异常展开、反射运行时与 C API；标准库在 `cangjie_runtime/stdlib/libs/std`。（证据：`~/sources/cangjie/official/cangjie_runtime/README_zh.md`）
- [S] 编译器管线：词法 → 语法 → 宏展开 → 语义分析 → CHIR 生成与优化 → LLVM IR → 目标机器码；支持 Windows/Linux/macOS(x64/arm64) 与 ohos-aarch64 交叉编译。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `cangjie_build` 给出 Linux/macOS/OHOS/Android/Windows 交叉编译与 SDK 集成构建指南。（证据：`~/sources/cangjie/official/cangjie_build/`）
- [S] C 互操作：`foreign func foo(...)` 声明 + `@C` 注解 + `inout`/`CPointer<T>`，由 `[ffi.c]` 配置链接库；支持回调与 C 头文件绑定生成工具 `cjbind`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/FFI/cangjie-c.md`）
- [S] 多平台互操作仓库 `cangjie_multiplatform_interop` 提供 Java（JNI/CJVM）与 Objective-C（iOS）桥接；`std.interop.arkts` 面向鸿蒙 ArkTS。（证据：`~/sources/cangjie/official/cangjie_multiplatform_interop/`）
- [S] 跨平台 CJMP 使用 `--common-part-cjo`/`--output-type=chir` 生成公共 CHIR 层，再按平台分别编译。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/multiplatform/common_platform.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_build` |
| `~/sources/cangjie/official/cangjie_build/` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/FFI/cangjie-c.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/multiplatform/common_platform.md` |
| `~/sources/cangjie/official/cangjie_multiplatform_interop/` |
| `~/sources/cangjie/official/cangjie_runtime/README_zh.md` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/05-nop-platform/hosts-and-runtime.md。

## 5. 相关文档

[ai-and-tooling.md](ai-and-tooling.md) · [concurrency-and-transactions.md](concurrency-and-transactions.md) · [data-formats-and-records.md](data-formats-and-records.md) · [kernel-core.md](kernel-core.md) · [model-first-and-codegen.md](model-first-and-codegen.md) · [network-and-protocols.md](network-and-protocols.md) · [persistence-and-orm.md](persistence-and-orm.md) · [platform-landscape.md](platform-landscape.md) · [query-rpc-dto.md](query-rpc-dto.md) · [remaining-modules.md](remaining-modules.md) · [resources-and-cache.md](resources-and-cache.md) · [reusable-modules.md](reusable-modules.md)
