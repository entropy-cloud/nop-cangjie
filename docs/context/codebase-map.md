# Codebase Map

## Purpose

This file gives AI agents a compact map of the live repository so they do not rediscover the structure by repeatedly searching imports and directories.

Keep it current enough to route common work. Do not turn it into a full architecture document.

## Entry Points

| Area | Path | Notes | Last Verified | Confidence |
| --- | --- | --- | --- | --- |
| Cangjie module manifest | `cjpm.toml` | module `entropy-cloud/nop-cangjie`, `src-dir = "src/lib"`, `output-type = "static"`, dependencies in `[dependencies]` | 2026-12-21 | high |
| Library package | `src/lib/` | `backoff.cj` + blackbox `backoff_test.cj` + whitebox `backoff_wbtest.cj` | 2026-12-21 | high |
| Executable package | `cmd/main/` | imports `entropy-cloud/nop-cangjie/src/lib`; `pkgtype(kind: "executable")` | 2026-12-21 | high |
| Verified examples | `examples/<topic>/` | `basics`, `traits`, `errors`, `testing`, `concurrency`, `js_interop`, `c_ffi`, `packages/{lib,app}` + 嵌套 module `registry`（`find examples -name cjpm.toml` 为准）；每个都是带内联测试的包 | 2026-12-21 | high |
| Web-framework packages | `examples/web/` | 6+ 包（minimal_http、pg_crud、graphql_exec、graphql_schema、http_router_wasm_probe、fullstack_notes/{server,browser,notes}）；真 PostgreSQL 集成测试（env 门控）+ CJNative/CJVM 探针；注意各 `cjpm.toml` 的 `compile-option` / `[target.<triple>]` 声明 | 2026-12-26 | high |
| Prototype packages | `examples/prototypes/` | 8+ 包（delta_merge、doc_meta、enum_vm、eql_subset、mqtt_codec、porting_verify、state_machine、ts_query、value_and_errors）；first-batch 提升源 | 2026-12-26 | high |
| Parser walkthrough | `examples/parser_walkthrough/` | 分阶段解析器教学样例 | 2026-12-26 | high |
| Compatibility suite | `nop-compat/` | recorder/runner/suite——跨实现 Nop 兼容套件孵化区；owner doc `docs/architecture/nop-compat-suite.md` | 2026-12-26 | high |
| Audit probes | `examples/audit_probes/` | nested module (root `moon` commands skip it); 41 probes backing the docs/design deep audit, several intentionally broken; rerun with `../../examples/audit_probes/run-all.sh`; never `cjfmt` the whole module | 2026-12-26 | high |
| AI development guide | `docs/architecture/cangjie-dev-guide.md` | normative Cangjie practice; rule ids G1–G30 | 2026-12-21 | high |
| Guide verification | `docs/references/cangjie-guide-verification.md` | rule → example → command mapping | 2026-12-21 | high |
| Cangjie research | `docs/references/cangjie-research.md` | evidence-graded research questions RQ1–RQ7 | 2026-12-21 | high |
| Project scan | `docs/input/project-scan.md` | real toolchain versions and command results | 2026-12-21 | high |
| AGE workflow tooling | `tools/*.mjs` | doc guards, plan status, commit plan, drift check | 2026-12-21 | high |
| Git hook | `.githooks/pre-commit` | runs timeliness/garbled/plan checks; wired via `core.hooksPath` | 2026-12-21 | high |
| CI | `.github/workflows/check.yml` | `cangjie` job (check/fmt/test) + `age-docs` job | 2026-12-21 | high |

## Common Change Routes

| Task Type | Start Here | Then Check | Verification | Last Verified | Confidence |
| --- | --- | --- | --- | --- | --- |
| Add a Cangjie package | new directory with `cjpm.toml` | `cjpm.toml` (no change needed), importers | `cjpm build` | 2026-12-21 | high |
| Add or change a guide rule | `docs/architecture/cangjie-dev-guide.md` | rule id table, `examples/`, verification doc | `cjpm test` + `node tools/check-doc-references.mjs` | 2026-12-21 | high |
| Add a verified example | `examples/<topic>/cjpm.toml` + `.cj` | guide rule id it backs | `cjpm test examples/<topic>` | 2026-12-21 | high |
| Add a dependency | `cjpm add owner/pkg` | `cjpm.toml` import block | `cjpm build` | 2026-12-21 | high |
| Change toolchain/backend assumptions | `cjpm.toml` (`output-type`) | `docs/context/project-context.md`, guide §7 | `cjpm test` | 2026-12-21 | high |
| Change AGE doc guards | `tools/*.mjs` | pre-commit hook, CI `age-docs` job | `node tools/check-doc-references.mjs` etc. | 2026-12-21 | high |
| Add or change a nop-compat case | `nop-compat/suite/`（资源）+ `nop-compat/runner/`（消费） | owner doc `docs/architecture/nop-compat-suite.md`、`docs/roadmaps/nop-compat-suite-roadmap.md` | suite runner 实跑 + `node tools/check-doc-references.mjs` | 2026-12-26 | high |
| Update roadmap/plan status | `docs/roadmaps/`, `docs/plans/` | `docs/age-guides/roadmap-authoring.md` | `node tools/plan-status.mjs --roadmap <file>` | 2026-12-21 | high |

## Large Or Fragile Files

| Path | Risk | Preferred Approach |
| --- | --- | --- |
| `docs/architecture/cangjie-dev-guide.md` | normative; rule ids are referenced by the verification doc | change the rule and its evidence together; never renumber silently |
| `docs/references/cangjie-guide-verification.md` | claims must match runnable examples | re-run `cjpm test` before editing results |
| `tools/plan-status.mjs`, `tools/consumer-ledger.mjs` | vendored AGE engine logic | do not edit; treat as upstream |
| `tools/vendor/js-yaml.mjs` | vendored dependency | do not edit |
| `.githooks/pre-commit` | runs the doc guards on every commit | keep fail-open behavior (no Node → skip) |
| `cjpm.toml` | module identity and dependency block | edit through `cjpm add`/`cjpm remove` where possible |

## Project-Specific Search Hints

- Consumer plan inventory: `node tools/plan-status.mjs --list`; unfinished query: `--unfinished`. Use built-in Read tools for actual plan content. Delivery workflow: `docs/age-guides/roadmap-goal-execution.md`.
- Cangjie API discovery: `cjpm ide doc "<query>"` (better than grep), `cjpm ide outline .`, `cjpm ide peek-def <sym>`.
- Guide rule anchors: `grep -n 'G[0-9]\\+' docs/architecture/cangjie-dev-guide.md`.
- Example inventory: `find examples -name 'cjpm.toml'`.
- Avoid editing generated files: `*.cjo` (`pkg.generated.cjo`), `_build/`.

## Update Rule

Update this file when a change creates a new major entry point, moves common code, adds a new test location, or repeatedly causes agents to rediscover the same path.

If a listed path is missing, placeholders remain, or live imports contradict this map, do not treat the map as authority. Verify with the live repo, then update the map or mark the row low confidence before implementation.
