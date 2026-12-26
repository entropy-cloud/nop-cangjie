# Cangjie 迁移调研语料

> 何时读我：进入 docs/cangjie-guide/ 时先读本页。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

本目录是 Nop 平台与相关应用向 Cangjie 迁移的深度调研语料，与 nop-moonbit 的 `docs/moonbit-guide/` 逐章节对齐，覆盖语言、解析、工程、移植、Nop 平台 20 个主题、应用、迁移难点与 Web 框架 11 项工作。

## 1. 本专题结论与 Cangjie 事实

- 每条核心结论标注 `[V]` 本仓库实测、`[S]` 官方源码/文档、`[E]` 生态库源码、`[U]` 未验证；一手证据根为 `~/sources/cangjie`。
- 目录编号 00–08 与 nop-moonbit 完全一致；仅 `07-porting-difficulties/nop-platform/02-no-reflection.md` 在 Cangjie 中语义演化为「默认 SDK 无反射 + 编译期替代」，保留文件名以便跨仓库对齐。

### 支撑事实

- [S] 仓颉是用于全场景应用开发的静态强类型、多范式语言，兼顾开发效率与运行性能；支持函数式、命令式、面向对象与声明式 UI/EDSL。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [S] 双后端：CJNative 编译为原生二进制；CJVM 编译为字节码在虚拟机运行（当前 CJVM 仅 Linux SDK 提供，本机 1.2.1 SDK 为 `cjnative`, `aarch64-apple-darwin`）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [S] 自动内存管理（GC）+ 运行时数组越界/溢出检查；抢占式 M:N 用户态轻量线程；词法宏、尾随 lambda、属性与操作符重载支持 EDSL。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [V] 工具链版本：`cjc`/`cjpm` 1.2.1；`cjfmt`/`cjlint`/`cjdb`/`cjcov`/`cjprof`/`LSPServer` 位于 `tools/bin`；激活用 `source ~/sources/cangjie/sdk/cangjie/envsetup.sh`。（证据：`~/sources/cangjie/sdk/cangjie/envsetup.sh`）
- [V] 根包构建与测试已实测：`cjpm build`、`cjpm test`（`std.unittest` 的 `@Test` 宏）。（证据：`docs/context/project-context.md`）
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
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md` |
| `~/sources/cangjie/sdk/cangjie/envsetup.sh` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/README.md。

## 5. 相关文档

[00-introduction.md](00-introduction.md) · [index.md](index.md)
