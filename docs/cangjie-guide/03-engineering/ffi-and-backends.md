# FFI 与多后端

> 何时读我：对接 C 库、Java/ArkTS/ObjC 与跨平台编译。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 的 C FFI 是一等能力：`foreign` 声明 + `@C` 注解 + `cptr`/`inout`；跨语言还可使用 Java、ObjC 与 ArkTS 互操作层。

## 1. 本专题结论与 Cangjie 事实

- [S] `cangjie-c.md` 说明 `@C` 注解、结构体映射、回调与内存所有权；`cjbind` 可从 C 头文件自动生成 FFI 声明。
- [S] `cangjie_multiplatform_interop/java` 与 `objc` 提供 Java/Objective-C 桥接；`std.interop.arkts` 面向鸿蒙。
- [S] 条件编译通过 `when(...)` 与编译期宏/条件实现，可按平台隔离 FFI 实现。
- [S] 跨平台 CJMP 使用 `--output-type=chir` 输出公共中间表示再分别编译目标平台。

### 支撑事实

- [S] C 互操作：`foreign func foo(...)` 声明 + `@C` 注解 + `inout`/`CPointer<T>`，由 `[ffi.c]` 配置链接库；支持回调与 C 头文件绑定生成工具 `cjbind`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/FFI/cangjie-c.md`）
- [S] 多平台互操作仓库 `cangjie_multiplatform_interop` 提供 Java（JNI/CJVM）与 Objective-C（iOS）桥接；`std.interop.arkts` 面向鸿蒙 ArkTS。（证据：`~/sources/cangjie/official/cangjie_multiplatform_interop/`）
- [S] 跨平台 CJMP 使用 `--common-part-cjo`/`--output-type=chir` 生成公共 CHIR 层，再按平台分别编译。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/multiplatform/common_platform.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/FFI/cangjie-c.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/multiplatform/common_platform.md` |
| `~/sources/cangjie/official/cangjie_multiplatform_interop/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `JNA / JNI` | `@C FFI / cangjie_multiplatform_interop/java` |
| `GraalVM native-image` | `CJNative 原生编译` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/03-engineering/ffi-and-backends.md。

## 5. 相关文档

[async-and-concurrency.md](async-and-concurrency.md) · [debugging.md](debugging.md) · [packages-and-build.md](packages-and-build.md) · [performance.md](performance.md) · [publishing.md](publishing.md) · [testing.md](testing.md) · [总路由](../index.md)
