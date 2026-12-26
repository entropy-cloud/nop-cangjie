# entropy-cloud/nop-cangjie

Nop platform reference implementation research workspace on Cangjie (仓颉) + ecosystem seed.

AGE-governed Cangjie development workspace, aligned with `~/app/nop-moonbit` in scope,
work-item coverage, document taxonomy, prototype evidence, and verification discipline.

- AI development guide: `docs/architecture/cangjie-dev-guide.md`
- Cangjie research notes: `docs/references/cangjie-research.md`
- Guide corpus: `docs/cangjie-guide/index.md`
- Roadmaps: `docs/roadmaps/README.md`
- Alignment ledger vs. nop-moonbit: `docs/analysis/2026-12-26-cangjie-moonbit-alignment.md`

## Quick start

```bash
source ~/sources/cangjie/sdk/cangjie/envsetup.sh
cjc --version
cjpm --version
cjpm build
cjpm test
cjpm run --name nop_cangjie_cli
```

SDK used for verification: Cangjie 1.2.1 (`cjnative`, `aarch64-apple-darwin`).
Source corpus: `~/sources/cangjie` (13 official repositories, 60+ TPC ecosystem libraries, SDK).

## Layout

```
cjpm.toml             workspace manifest (cjpm [workspace])
src/                  core library packages (value/error, doclexer/docast/docmeta)
cmd/                  CLI executable package
modules/              promoted nop-* modules (nop-core, nop-eql, ...)
examples/             verified guide examples + first-batch prototypes + web samples
nop-compat/           cross-implementation compatibility suite (recorder/runner/suite)
tools/                AGE doc guards and ledger tools (zero npm deps)
docs/                 AGE workflow, Cangjie research corpus, architecture, roadmaps
```
