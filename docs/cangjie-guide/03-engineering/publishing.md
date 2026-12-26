# 模块发布与中心仓

> 何时读我：规划 nop-* 模块的打包与发布门禁。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

`cjpm publish` 对接 `pkg.cangjie-lang.cn` 中心仓；`cjpm bundle` 生成分发压缩包。发布需要人工授权，CI 仅做到 dry-run / 清单审阅。

## 1. 本专题结论与 Cangjie 事实

- [S] `official/cangjie_docs/docs/central-repo` 说明中心仓组织名、包名与版本规范。
- [S] `cjpm check` 在发布前校验依赖与元数据一致性；`cjpm.lock` 锁定解析结果。
- [V] 本仓库对齐 nop-first-batch WI3/WI19：CI 门禁止于 `cjpm build` + `cjpm test` + `cjfmt` + 发布清单审阅，不自动 publish。

### 支撑事实

- [S] `cjpm publish` 将模块发布到仓颉中心仓（`pkg.cangjie-lang.cn`）；`cjpm check` / `update` 维护 `cjpm.lock`；`cjpm bundle` 打包分发物。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [S] `cangjie_docs/docs/central-repo` 说明中心仓规范；发布属于需要人工授权的保护动作。（证据：`~/sources/cangjie/official/cangjie_docs/docs/central-repo/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/central-repo` |
| `~/sources/cangjie/official/cangjie_docs/docs/central-repo/` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/03-engineering/publishing.md。

## 5. 相关文档

[async-and-concurrency.md](async-and-concurrency.md) · [debugging.md](debugging.md) · [ffi-and-backends.md](ffi-and-backends.md) · [packages-and-build.md](packages-and-build.md) · [performance.md](performance.md) · [testing.md](testing.md) · [总路由](../index.md)
