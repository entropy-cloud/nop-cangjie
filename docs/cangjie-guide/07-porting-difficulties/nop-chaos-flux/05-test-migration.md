# 测试迁移

> 何时读我：将 TS/Jest/Vitest 用例迁移到 std.unittest。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

纯逻辑测试可直接平移为 `@Test` 函数并复用相同向量；DOM/快照测试保留在 TS 侧，通过跨实现兼容套件 `nop-compat` 对齐输入输出。

## 1. 本专题结论与 Cangjie 事实

- [V] `@Test` + `@Assert` 实测通过；`examples/prototypes/porting_verify/test_migration` 对齐迁移向量。
- [S] `nop-compat` 的 recorder/runner 提供参考输入输出，避免只比测试数量不比语义。

### 支撑事实

- [S] `std.unittest` 提供 `@Test` / `@TestCase` / `@TestBuilder` / `@Bench` / `@Assert` 宏、mock、属性测试与报告导出。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/unittest/`）
- [V] `import std.unittest.*` + `import std.unittest.testmacro.*` + `@Test func test_x() { @Assert(cond) }` + `cjpm test` 实测通过。（证据：`src/lib/backoff_test.cj`）
- [S] `cjpm test` 支持 `--filter`/`--bench` 等；`cjcov` 统计覆盖率，`cjlint` 静态检查，`cjfmt` 格式化。（证据：`~/sources/cangjie/official/cangjie_tools/cjpm/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/unittest/` |
| `~/sources/cangjie/official/cangjie_tools/cjpm/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Vitest / Jest` | `std.unittest @Test + nop-compat 跨实现用例` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../05-test-migration.md。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [01-kernel-ui-split.md](01-kernel-ui-split.md) · [02-state-model.md](02-state-model.md) · [03-ts-types.md](03-ts-types.md) · [04-expression-and-compiler.md](04-expression-and-compiler.md) · [README.md](README.md) · [总路由](../index.md)
