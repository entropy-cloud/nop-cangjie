# 包与构建

> 何时读我：组织 cjpm.toml、模块与依赖。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 的编译单元是 module（一个 `cjpm.toml`）与 package（源码目录及 `package` 声明）；`cjpm` 统一管理依赖、构建、测试与发布。

## 1. 本专题结论与 Cangjie 事实

- [V] `cjpm.toml` 必填 `cjc-version`、`name`、`version`、`output-type`；1.2.1 的合法 `output-type` 为 `static`/`dynamic`/`executable`。
- [V] 模块内每个源文件（含 `src/main.cj`）的包声明必须与 `[package].name` 一致；`import` 语句必须位于 `package` 声明之后、其他声明之前。
- [S] `[workspace]` 与 `[package]` 互斥；本仓库用根 `cjpm.toml`（`[package]`）+ `cjpm.work.toml` 记录逻辑工作区成员。
- [S] `cjpm tree` 展示包依赖；`cjpm check`/`update` 维护 `cjpm.lock`；`[dependencies]` 支持 `path` 与 `git` 源。

### 支撑事实

- [S] `cjpm` 子命令：init / check / update / tree / build / run / test / bench / clean / bundle / publish / install / uninstall。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [V] `cjpm.toml` 的 `output-type` 在 1.2.1 实际取值是 `static` / `dynamic` / `executable`（官方文档中的 `staticlib` 会报 `the 'output-type' field ... is wrong`）。（证据：`docs/context/project-context.md`）
- [V] `cjpm` 构建的模块要求包声明名与 `cjpm.toml` 的 `name` 一致；`package main` 非法（`main` 是关键字），入口文件可不写 `package` 直接用 `cjc` 编译。（证据：`docs/cangjie-guide/03-engineering/packages-and-build.md`）
- [S] `cjpm.toml` 支持 `[workspace]`（members / build-members / test-members）或 `[package]`，两者互斥；支持 `[dependencies]`（`path`/`git`）、`[ffi.c]`、`[profile]`、`[target.<triple>]`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [S] `cjc` 支持 `--experimental --enable-local-mode`（实验性 local mode / 模态类型），与跨平台 CJMP、增量编译、mock 不兼容。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/modal_type/modal_overview.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/modal_type/modal_overview.md` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Maven pom.xml / module` | `cjpm.toml / package` |
| `moon.mod + moon.pkg` | `cjpm.toml + package 声明` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/03-engineering/packages-and-build.md。

## 5. 相关文档

[async-and-concurrency.md](async-and-concurrency.md) · [debugging.md](debugging.md) · [ffi-and-backends.md](ffi-and-backends.md) · [performance.md](performance.md) · [publishing.md](publishing.md) · [testing.md](testing.md) · [总路由](../index.md)
