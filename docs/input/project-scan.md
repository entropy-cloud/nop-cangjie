# Project Scan

> WI1 deliverable. Real observations from this repository and `~/sources/cangjie` on 2026-12-26, not template assumptions.

## Stack

| Layer | Choice | Evidence |
| --- | --- | --- |
| Language | Cangjie (仓颉), static strong-typed multi-paradigm | `cjc --version` |
| Build / package manager | `cjpm` 1.2.1 | `cjpm --version` |
| Compiler | `cjc` 1.2.1 (`cjnative`, `aarch64-apple-darwin`) | `cjc --version` |
| Toolchain location | `~/sources/cangjie/sdk/cangjie` (activate via `envsetup.sh`) | `source .../envsetup.sh` |
| Source corpus | 13 official repos + 60 TPC ecosystem repos + J2CJ/CangjieMagic/cli-cj | `~/sources/cangjie/MANIFEST.md` |
| Workflow / docs | AGE 0.2.0 (Node.js >= 18 for `tools/*.mjs`) | `tools/`, `AGE_VERSION` |
| Version control | git, hooks at `.githooks` | `git config core.hooksPath` |

SDK activation:

```bash
source ~/sources/cangjie/sdk/cangjie/envsetup.sh
cjc --version
cjpm --version
```

## Command Inventory

- `cjpm init/check/update/tree/build/run/test/bench/clean/bundle/publish/install/uninstall`
- `cjc` (`--experimental --enable-local-mode`, `--output-type=chir`, `--target=...`, `--import-path`)
- `cjfmt`, `cjlint`, `cjdb`, `cjcov`, `cjprof`, `cjtrace-recover`, `LSPServer`

## Entry Points

| Area | Path | Notes |
| --- | --- | --- |
| Module manifest | `cjpm.toml` | `[package] name = "nop_cangjie"`, `src-dir = "src/lib"`, `output-type = "static"` |
| Workspace record | `cjpm.work.toml` | logical members aligned with `moon.work` |
| Library package | `src/lib/` | `package nop_cangjie`; `backoff.cj` + `backoff_test.cj` |
| CLI executable | `cmd/main/` | executable module depending on root via `[dependencies]` |
| Promoted modules | `modules/nop-core/`, `modules/nop-eql/` | library modules |
| Prototypes | `examples/prototypes/` | value/errors, eql_subset, enum_vm, delta_merge, state_machine, mqtt_codec, ts_query |
| Web samples | `examples/web/` | minimal_http, pg_crud, graphql_schema, graphql_exec, fullstack_notes |
| Compatibility suite | `nop-compat/` | recorder / runner / suite |
| Tooling guards | `tools/` | doc references, timeliness, garbled text, plan/roadmap ledger checks |

## Prebuilt SDK stdlib audit

`~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/` contains 43 `std.*.cjo` packages
(including `std.database.sql`, `std.sync`, `std.regex`, `std.unittest`, `std.ast`, `std.deriving`).
`std.reflect.cjo` and all `stdx.*.cjo` are **absent** from the prebuilt SDK; `import std.reflect.*` fails locally
with `can not find package 'std.reflect'`.

## Real Verification Commands

See `docs/context/project-context.md` for the authoritative command table and
`docs/references/cangjie-guide-verification.md` for recorded outputs.
