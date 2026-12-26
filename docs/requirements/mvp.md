# MVP Scope

## Purpose

Define the smallest credible product scope.

## Baseline

- Must-have features: Nop 参考实现的发布基线 + 离线核心（载体：`docs/roadmaps/nop-first-batch-roadmap.md` 的发布基线与离线核心 work items）；Cangjie module 骨架（库 + CLI）；AI 开发指南；规则样例；项目基线文档；roadmap/plan/审计/日志工作流。
- Deferred features: 对外发布（`cjpm publish`——发布本身 ask-first，MVP 止于发布就绪）、完整 FFI 矩阵、module map §6.9 业务应用。
- Manual operations allowed in MVP: 安装 Cangjie 工具链（`~/.moon`）；设置 `PATH`。
- Mocked or simulated integrations allowed in MVP: 无；Cangjie 中心仓 (pkg.cangjie-lang.cn) 只做只读查询；真库集成测试按 `docs/context/project-context.md` 的 PostgreSQL 前置条件门控。
- Exit criteria for MVP completion: `cjpm build`、`cjpm build`、`cjpm test`、`cjfmt --check`、AGE doc guards 全绿；独立闭包审计接受。

## Rule

This file owns the current MVP boundary only.

Do not duplicate long-term product vision from `docs/architecture/project-vision.md` or current app behavior from `docs/design/app-overview.md`.
