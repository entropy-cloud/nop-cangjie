# Cangjie 调研文档路由

> 何时读我：按任务/主题/关键词查找具体调研文档。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

路由表按「任务 / 主题 / 关键词 / 文档」四列组织，覆盖 Cangjie 语言事实、解析器生态、工程实践、Nop 平台各层、四个源项目迁移难点与 Web 框架选型。

## 1. 本专题结论与 Cangjie 事实

- 示例路由：要判断异常模型 → `02-language/errors-and-effects.md` 与 `07-porting-difficulties/nop-platform/01-error-model.md`；要选 Web 方案 → `08-web-frameworks/01-ecosystem-matrix.md` 与 `05-recommended-architecture.md`；要评估 J2CJ → `04-porting/java-to-cangjie.md`。

### 支撑事实

- [S] 仓颉是用于全场景应用开发的静态强类型、多范式语言，兼顾开发效率与运行性能；支持函数式、命令式、面向对象与声明式 UI/EDSL。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [S] 双后端：CJNative 编译为原生二进制；CJVM 编译为字节码在虚拟机运行（当前 CJVM 仅 Linux SDK 提供，本机 1.2.1 SDK 为 `cjnative`, `aarch64-apple-darwin`）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [S] 自动内存管理（GC）+ 运行时数组越界/溢出检查；抢占式 M:N 用户态轻量线程；词法宏、尾随 lambda、属性与操作符重载支持 EDSL。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [V] 工具链版本：`cjc`/`cjpm` 1.2.1；`cjfmt`/`cjlint`/`cjdb`/`cjcov`/`cjprof`/`LSPServer` 位于 `tools/bin`；激活用 `source ~/sources/cangjie/sdk/cangjie/envsetup.sh`。（证据：`~/sources/cangjie/sdk/cangjie/envsetup.sh`）
- [V] 根包构建与测试已实测：`cjpm build`、`cjpm test`（`std.unittest` 的 `@Test` 宏）。（证据：`docs/context/project-context.md`）
- [S] `cjpm` 子命令：init / check / update / tree / build / run / test / bench / clean / bundle / publish / install / uninstall。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [V] `cjpm.toml` 的 `output-type` 在 1.2.1 实际取值是 `static` / `dynamic` / `executable`（官方文档中的 `staticlib` 会报 `the 'output-type' field ... is wrong`）。（证据：`docs/context/project-context.md`）
- [V] `cjpm` 构建的模块要求包声明名与 `cjpm.toml` 的 `name` 一致；`package main` 非法（`main` 是关键字），入口文件可不写 `package` 直接用 `cjc` 编译。（证据：`docs/cangjie-guide/03-engineering/packages-and-build.md`）
- [S] `cjpm.toml` 支持 `[workspace]`（members / build-members / test-members）或 `[package]`，两者互斥；支持 `[dependencies]`（`path`/`git`）、`[ffi.c]`、`[profile]`、`[target.<triple>]`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [S] `cjc` 支持 `--experimental --enable-local-mode`（实验性 local mode / 模态类型），与跨平台 CJMP、增量编译、mock 不兼容。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/modal_type/modal_overview.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/modal_type/modal_overview.md` |
| `~/sources/cangjie/sdk/cangjie/envsetup.sh` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/index.md。

## 5. 相关文档

[专题目录](README.md) · [00-introduction.md](00-introduction.md) · [README.md](README.md)
