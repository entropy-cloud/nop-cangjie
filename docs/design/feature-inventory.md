# Feature Inventory

## Purpose

Track the stable feature map for the application.

## Supported Features

| Feature name | Status | Owner doc | Requirement source | Notes |
| --- | --- | --- | --- | --- |
| Cangjie module skeleton | supported | `docs/architecture/system-baseline.md` | `docs/roadmaps/cangjie-foundation-roadmap.md` WI2 | `cjpm.toml`, `src/lib`, `cmd/main`; 30 tests（js 32），cjnative/native 有 unsupported |
| AI-oriented Cangjie dev guide | supported (draft) | `docs/architecture/cangjie-dev-guide.md` | roadmap WI4 | rules G1–G30；未验证：`foreign_library`、发布流程 |
| Verified examples | supported | `docs/references/cangjie-guide-verification.md` | roadmap WI5 | `examples/{basics,traits,errors,testing,concurrency,js_interop,c_ffi,packages/{lib,app}}` + 嵌套 module `registry` |
| Cangjie deep-research note | supported | `docs/references/cangjie-research.md` | roadmap WI3 | RQ1–RQ7 with evidence grades |
| AGE workflow (roadmap → plan → audit → log) | supported | `docs/age-guides/roadmap-goal-execution.md` | template baseline | pre-commit hook + `tools/` scripts |
| Project baseline docs | supported | `docs/context/`, `docs/architecture/`, `docs/design/` | roadmap WI6 | filled 2026-12-21 |
| Async example | supported | `docs/architecture/cangjie-dev-guide.md` §7 | G17 verified | `examples/concurrency`; cjnative unsupported |
| JS FFI example | supported | `docs/architecture/cangjie-dev-guide.md` §7 | G18 verified | `examples/js_interop` (js target only) |
| Registry dependency example | supported | `docs/architecture/cangjie-dev-guide.md` §8 | G21 verified | `examples/registry`（嵌套 module，`stdx@0.5.10`） |
| Publishing flow | not started | `docs/architecture/system-baseline.md` | `docs/roadmaps/nop-first-batch-roadmap.md` WI1/WI3 | requires account + human approval（ask-first，止于发布就绪） |

## Rule

This file is not a backlog dump. Keep it to supported or actively owned features.
