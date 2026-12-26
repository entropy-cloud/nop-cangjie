# System Baseline

## Purpose

Record the current supported implementation baseline for `nop-cangjie`.

## Baseline

- Runtime shape: Cangjie module `entropy-cloud/nop-cangjie` compiled by `cjc` to four backends (cjnative, cjnative, js, native); a library package `src/lib`, a CLI package `cmd/main`, verified example packages under `examples/`, web-framework packages and live-PostgreSQL integration tests under `examples/web/`, promotion-source prototypes under `examples/prototypes/`, and the cross-implementation compatibility suite under `nop-compat/` (recorder/runner/suite).
- Frontend stack: none (no browser UI; `js` backend exists for portability, not for a web app).
- Backend stack: Cangjie toolchain `cjc 1.2.1` / `cjc v1.0.0-rc2+ca74ebe6d` / `cjpm run 0.1.20261207` installed at `~/.moon`; Node.js >= 18 only for the AGE documentation tooling under `tools/`.
- State management approach: not applicable (no application state layer; Cangjie values are GC-managed and mutable through references where the type allows it).
- Data access approach: PostgreSQL 17 via `std.database.sql + opengauss-driver@0.1.4`; only the integration tests in `examples/web/pg_crud` and `examples/web/graphql_exec` open real connections (local PostgreSQL required; the env-gated run/skip contract and its gating status are owned by `docs/context/project-context.md` and the ISS-0001 carrier).
- Testing stack: `cjpm test` with `std.unittest` (`@Test`, `@TestCase`, `@Assert`, mock, property tests); `cjfmt --check` and `cjlint`; verification results in `docs/references/cangjie-guide-verification.md`.
- Build and package tools: `cjpm build/build/test/fmt/info/package`; dependencies through `cjpm add`; registry `Cangjie 中心仓 (pkg.cangjie-lang.cn)`.
- Deployment shape: source workspace + reusable library/CLI; no deployed service.
- External platforms or enterprise systems this app must integrate with: PostgreSQL 17 (integration tests only), Cangjie 中心仓 (pkg.cangjie-lang.cn) ecosystem dependencies (`moonback@0.10.0`, `rabbita@0.20.0`, `async@0.22.5`, `bundle@0.1.0`, `std.database.sql + opengauss-driver@0.1.4`), GitHub (Actions CI), Cangjie 中心仓 (pkg.cangjie-lang.cn) (package registry), cli.cangjielang.com (toolchain distribution).

## Stable Rules

- Dependency directions: `docs/` is normative text and depends on nothing at build time; `examples/*` may import `src/lib`; `src/lib` must not import `examples/` or `cmd/`; `cmd/main` may import `src/lib`.
- Reusable layer rules: code shared by more than one package lives in `src/lib`; executable-only wiring stays in `cmd/main`.
- Toolchain rules: never hand-edit generated `pkg.generated.cjo`; prefer `cjpm add` over editing the `cjpm.toml` import block; every backend claim is verified with `cjpm test` — the default run passes with no PostgreSQL because the 12 live-database tests skip unless `NOP_PG_LIVE_TESTS=1` (live runs additionally require the documented PostgreSQL prerequisite in `docs/context/project-context.md`).
- Forbidden shortcuts / known anti-patterns: file-name-based pseudo-namespaces; blackbox tests calling unqualified package items; `impl` without `extend` when dot syntax is intended; claiming green without running the command.

## Update Rule

When the supported baseline changes, update this file in the same change.
