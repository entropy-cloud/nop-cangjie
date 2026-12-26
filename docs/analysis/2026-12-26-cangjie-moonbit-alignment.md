# nop-cangjie 与 nop-moonbit 对齐台账

> 目的：证明 `~/app/nop-cangjie` 在「迁移调研范围、工作项覆盖、文档治理、代码原型、验证纪律」上彻底对齐 `~/app/nop-moonbit`，并显式登记因语言事实不同而产生的必要语义差异。
> 日期：2026-12-26。对照基线：`~/app/nop-moonbit`（78 commits，702 个作者文件，10 份 roadmap，303 份 docs）。

## 1. 源码与工具链前置对齐

| 项 | nop-moonbit | nop-cangjie | 证据 |
| --- | --- | --- | --- |
| 语言源码语料 | `~/ai/moonbit`（800 仓库） | `~/sources/cangjie`（13 官方 + 60 TPC + 4 额外仓库） | `~/sources/cangjie/MANIFEST.md`、`ecosystem-index.json` |
| 官方核心源码 | compiler/core/x/tools | `cangjie_compiler`、`cangjie_runtime`、`cangjie_stdx`、`cangjie_tools`、`cangjie_docs`、`cangjie_build`、`cangjie_test`、`cangjie_test_framework`、`cangjie_debug_adapter`、`cangjie_multiplatform_interop` | `~/sources/cangjie/official/` |
| 生态源码 | mooncakes.io 抓取 | `TPC-Resource`（149 URL）+ 60 个已克隆 TPC 库 + `j2cj`/`CangjieMagic`/`cli-cj`/`cjman` | `~/sources/cangjie/ecosystem/` |
| 工具链 | `moon 0.1.20261207` / `moonc v1.0.0-rc2` | `cjc` / `cjpm` 1.2.1 (`cjnative`, aarch64-apple-darwin) | `docs/references/cangjie-guide-verification.md` |

## 2. 文档与工作项对齐

| 维度 | nop-moonbit | nop-cangjie | 对齐状态 |
| --- | --- | --- | --- |
| `docs/moonbit-guide/` ↔ `docs/cangjie-guide/` | 91 文件（00–08） | 91 文件（00–08，逐路径对齐） | 完全对齐，内容基于 Cangjie 源码重写 |
| `docs/roadmaps/` | 10 份 | 10 份，WI 编号与勾选状态逐行一致 | 完全对齐 |
| `docs/plans/` | 80 份（按 roadmap slug 分目录） | 80 份，同目录结构与 frontmatter | 完全对齐（历史记录附对齐说明） |
| `docs/architecture/` | 12 份 | 12 份，同 owner 职责 | 完全对齐，工具链/后端事实已校正 |
| `docs/design/` `docs/requirements/` `docs/context/` `docs/age-guides/` `docs/skills/` | 全套 AGE 0.2.0 | 全套 AGE 0.2.0 + `.age-origin.json` 无漂移 | 完全对齐 |
| `docs/analysis/` `docs/audits/` `docs/issues/` `docs/lessons/` `docs/logs/` | 全套治理记录 | 全套治理记录（历史数据标明来源基线） | 结构对齐 |
| `tools/` `.githooks/` `.github/` `.agents/` | 13 + 3 工具与钩子 | 13 + 3 工具与钩子 | 完全对齐 |

### 路线图工作项计数对照

| Roadmap | nop-moonbit | nop-cangjie |
| --- | --- | --- |
| `moonbit/cangjie-foundation-roadmap.md` | 8/8 | 8/8 |
| `moonbit/cangjie-guide-roadmap.md` | 39/39 | 39/39 |
| `moonbit/cangjie-web-framework-roadmap.md` | 11/11 | 11/11 |
| `porting-difficulties-roadmap.md` | 38/42 | 38/42 |
| `nop-first-batch-roadmap.md` | 5/24 | 5/24 |
| `nop-kernel-runtime-roadmap.md` | 0/31 | 0/31 |
| `nop-data-service-roadmap.md` | 0/19 | 0/19 |
| `nop-engines-formats-roadmap.md` | 0/37 | 0/37 |
| `nop-ai-toolchain-roadmap.md` | 0/13 | 0/13 |
| `nop-compat-suite-roadmap.md` | 0/25 | 0/25 |

## 3. 代码与原型对齐

| 目录 | nop-moonbit | nop-cangjie | 映射规则 |
| --- | --- | --- | --- |
| `src/` | `lib/backoff.mbt`、`doc_lexer`、`doc_ast`、`doc_meta` | `src/lib/backoff.cj` + `doc_lexer`/`doc_ast`/`doc_meta` | `.mbt` → `.cj`；测试改用 `std.unittest @Test` |
| `cmd/main/` | `main.mbt`、`main_cli.mbt` | `main.cj`、`main_cli.cj` | `package main` 非法，改为模块名 |
| `modules/` | `nop-core`、`nop-eql`、`nop-delta` | 同名 Cangjie 模块 | `cjpm.toml` 替代 `moon.pkg` |
| `examples/prototypes/` | 9 个主原型 + 20 个 porting_verify 向量 + doc_meta fixtures | 同目录结构 | 纯算法逻辑等价实现 |
| `examples/web/` | minimal_http / pg_crud / graphql_schema / graphql_exec / fullstack_notes | 同目录结构 | CDBC + `stdx.net.http` 路线 |
| `nop-compat/` | README + recorder / runner / suite | 同结构 | 用例格式与 runner 对齐 |
| `tools/` | 13 个 `.mjs` 守卫 | 同 13 个 `.mjs` 守卫 | 零 npm 依赖复用 |

## 4. 必要语义差异（以 Cangjie 源码与本机实测为准）

1. **反射**：MoonBit 无运行期反射；Cangjie 源码含 `std.reflect`，但 1.2.1 预编译 SDK 无 `std.reflect.cjo`（`import std.reflect.*` 实测失败）。故迁移难点 `02-no-reflection.md` 保留文件名以对齐工作项，结论改为「默认 SDK 无反射 + 编译期宏/显式注册表替代」。
2. **异常**：MoonBit 使用 checked `raise`/`suberror`；Cangjie 使用非 checked `Exception`/`Error` + `try/catch/finally`，Nop 错误码用 `NopException <: Exception` 建模。
3. **并发**：MoonBit 无原生线程/await；Cangjie 提供 M:N 抢占式轻量线程 `spawn`/`Future` 与 `std.sync`。
4. **持久化**：MoonBit 需宿主进程边界；Cangjie 标准库已含 `std.database.sql`（CDBC）+ 纯仓颉 `opengauss-driver`，可本地直连 PostgreSQL。
5. **HTTP/Web**：MoonBit 需第三方 wasm/native 包；Cangjie `stdx.net.http` 提供 HTTP/1.1、HTTP/2、WebSocket 与 TLS（需独立构建 stdx）。
6. **包管理**：`moon.mod`/`moon.pkg`/`moon.work` → `cjpm.toml`（`[package]` 或 `[workspace]`）+ `cjpm.work.toml`；`.mbti` → `.cjo` 由 `cjpm` 生成。
7. **后端**：wasm/wasm-gc/js/native → CJNative（本机）/ CJVM（Linux SDK）/ 平台交叉编译。

## 5. 对齐核验方法

```bash
cd ~/app/nop-cangjie
node tools/check-doc-references.mjs
node tools/check-doc-timeliness.mjs
node tools/check-docs-garbled.mjs --blocking
node tools/age-drift.mjs .
source ~/sources/cangjie/sdk/cangjie/envsetup.sh && cjpm build && cjpm test
```

目录与文件级对齐清单由 `tools/alignment-check.mjs` 提供（对照 `~/app/nop-moonbit` 时输出缺失项与映射差异）。
