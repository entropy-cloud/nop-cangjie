# 应用工程通用约定

> 何时读我：建立 nop-app-* 风格的 Cangjie 应用骨架。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

应用按 `cjpm.toml` 模块组织，区分 `src/` 领域层、适配层与入口；测试用 `std.unittest`，外部依赖经 `cjpm.lock` 固定。

## 1. 本专题结论与 Cangjie 事实

- [S] `Cangjie-Examples` 与 `HarmonyOS-Examples` 提供官方多场景工程布局参考。
- [V] 根包构建要求 `package` 声明与模块名一致；入口可执行模块独立设 `cjpm.toml`。

### 支撑事实

- [S] `cjpm` 子命令：init / check / update / tree / build / run / test / bench / clean / bundle / publish / install / uninstall。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [V] `cjpm.toml` 的 `output-type` 在 1.2.1 实际取值是 `static` / `dynamic` / `executable`（官方文档中的 `staticlib` 会报 `the 'output-type' field ... is wrong`）。（证据：`docs/context/project-context.md`）
- [V] `cjpm` 构建的模块要求包声明名与 `cjpm.toml` 的 `name` 一致；`package main` 非法（`main` 是关键字），入口文件可不写 `package` 直接用 `cjc` 编译。（证据：`docs/cangjie-guide/03-engineering/packages-and-build.md`）
- [S] `cjpm.toml` 支持 `[workspace]`（members / build-members / test-members）或 `[package]`，两者互斥；支持 `[dependencies]`（`path`/`git`）、`[ffi.c]`、`[profile]`、`[target.<triple>]`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [S] `cjc` 支持 `--experimental --enable-local-mode`（实验性 local mode / 模态类型），与跨平台 CJMP、增量编译、mock 不兼容。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/modal_type/modal_overview.md`）
- [S] `std.unittest` 提供 `@Test` / `@TestCase` / `@TestBuilder` / `@Bench` / `@Assert` 宏、mock、属性测试与报告导出。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/unittest/`）
- [V] `import std.unittest.*` + `import std.unittest.testmacro.*` + `@Test func test_x() { @Assert(cond) }` + `cjpm test` 实测通过。（证据：`src/lib/backoff_test.cj`）
- [S] `cjpm test` 支持 `--filter`/`--bench` 等；`cjcov` 统计覆盖率，`cjlint` 静态检查，`cjfmt` 格式化。（证据：`~/sources/cangjie/official/cangjie_tools/cjpm/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/modal_type/modal_overview.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/unittest/` |
| `~/sources/cangjie/official/cangjie_tools/cjpm/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/06-applications/app-project-common.md。

## 5. 相关文档

[biz-domain-idioms.md](biz-domain-idioms.md) · [erp-landscape.md](erp-landscape.md) · [frontend-rendering.md](frontend-rendering.md) · [iot-landscape.md](iot-landscape.md) · [总路由](../index.md)
