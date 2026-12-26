# 测试策略

> 何时读我：为 Cangjie 模块编写单元测试与真库集成测试。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

`std.unittest` 提供 `@Test`/`@TestCase`/`@Assert`/mock/属性测试与 XML 报告；`cjpm test` 是统一入口。

## 1. 本专题结论与 Cangjie 事实

- [V] 最小测试：`import std.unittest.*` + `import std.unittest.testmacro.*`，在顶层函数写 `@Test func test_foo() { @Assert(cond) }`，运行 `cjpm test`。
- [S] `@TestCase` 用于测试类中的用例，`@Bench` 用于基准，`@Mock` 与 `std.unittest.mock` 提供 mock 能力。
- [V] 本仓库 `src/lib/backoff_test.cj` 已实测 2/2 通过；真库集成测试用 `NOP_PG_LIVE_TESTS=1` 门控以避免默认测试依赖 PostgreSQL。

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
| `JUnit 5 @Test` | `std.unittest @Test / @TestCase` |
| `AssertJ / Mockito` | `@Assert / std.unittest.mock` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/03-engineering/testing.md。

## 5. 相关文档

[async-and-concurrency.md](async-and-concurrency.md) · [debugging.md](debugging.md) · [ffi-and-backends.md](ffi-and-backends.md) · [packages-and-build.md](packages-and-build.md) · [performance.md](performance.md) · [publishing.md](publishing.md) · [总路由](../index.md)
