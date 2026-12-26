# AI 与工具链

> 何时读我：为 Cangjie 项目建立 AI 辅助开发与检查工具。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 提供 LSPServer、cjfmt、cjlint 与文档生成；社区有 CangjieSkills、cangjie-docs-mcp 与 CangjieMagic Agent DSL。

## 1. 本专题结论与 Cangjie 事实

- [S] `official/cangjie_tools/cangjie-language-server` 与 SDK `tools/bin/LSPServer` 提供语义级导航。
- [E] `CangjieMagic`（TPC G-Star 毕业项目）提供声明式 Agent DSL 与 MCP 支持；`Cangjie-SIG/cangjie-docs-mcp` 提供文档检索 MCP。

### 支撑事实

- [S] `cjpm` 子命令：init / check / update / tree / build / run / test / bench / clean / bundle / publish / install / uninstall。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [V] `cjpm.toml` 的 `output-type` 在 1.2.1 实际取值是 `static` / `dynamic` / `executable`（官方文档中的 `staticlib` 会报 `the 'output-type' field ... is wrong`）。（证据：`docs/context/project-context.md`）
- [V] `cjpm` 构建的模块要求包声明名与 `cjpm.toml` 的 `name` 一致；`package main` 非法（`main` 是关键字），入口文件可不写 `package` 直接用 `cjc` 编译。（证据：`docs/cangjie-guide/03-engineering/packages-and-build.md`）
- [S] `cjpm.toml` 支持 `[workspace]`（members / build-members / test-members）或 `[package]`，两者互斥；支持 `[dependencies]`（`path`/`git`）、`[ffi.c]`、`[profile]`、`[target.<triple>]`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [S] `cjc` 支持 `--experimental --enable-local-mode`（实验性 local mode / 模态类型），与跨平台 CJMP、增量编译、mock 不兼容。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/modal_type/modal_overview.md`）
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
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/modal_type/modal_overview.md` |
| `~/sources/cangjie/official/cangjie_tools/cangjie-language-server` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/05-nop-platform/ai-and-tooling.md。

## 5. 相关文档

[concurrency-and-transactions.md](concurrency-and-transactions.md) · [data-formats-and-records.md](data-formats-and-records.md) · [hosts-and-runtime.md](hosts-and-runtime.md) · [kernel-core.md](kernel-core.md) · [model-first-and-codegen.md](model-first-and-codegen.md) · [network-and-protocols.md](network-and-protocols.md) · [persistence-and-orm.md](persistence-and-orm.md) · [platform-landscape.md](platform-landscape.md) · [query-rpc-dto.md](query-rpc-dto.md) · [remaining-modules.md](remaining-modules.md) · [resources-and-cache.md](resources-and-cache.md) · [reusable-modules.md](reusable-modules.md)
