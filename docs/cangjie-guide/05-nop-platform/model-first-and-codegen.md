# 模型驱动与代码生成

> 何时读我：设计 Nop 元模型 → Cangjie 代码的生成链。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Nop 的模型优先（Model-First）在 Cangjie 中有三条落地路径：词法宏生成、编译期 `stdx.chir` 生成、以及外部生成器输出 `.cj` 源码后纳入 cjpm 构建。

## 1. 本专题结论与 Cangjie 事实

- [S] `std.ast` + 词法宏可在编译期将 DSL/元模型转换为 Cangjie 声明。
- [S] `stdx.chir` 提供 CHIR 级注解与 IR 构造，适合需要跨包元数据的代码生成。
- [V] 默认 SDK 无运行期 `std.reflect.cjo`，因此元模型映射宜在编译期物化（与 nop-moonbit 的 `reflect_gen` 思路一致，但载体改为宏/CHIR/源码生成器）。

### 支撑事实

- [S] 仓颉的词法宏在编译期对 token 流做变换，支持 `quote`/`splice`、语法节点 `Tokens`/`Token`、宏包定义与导入、错误诊断上报。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/Macro/`）
- [S] `std.ast` 提供 AST 节点类型，`stdx.chir` 提供 CHIR 构造/序列化/注解能力，是编译期代码生成（如元模型/反射清单生成）的落点。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/ast/、official/cangjie_stdx/src/stdx/chir/`）
- [S] 注解（annotation）通过 `@!` 自定义宏/注解实现，可携带编译期元数据；与运行期反射不同。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/anno.md`）
- [S] `cangjie_runtime/stdlib/libs/std/reflect` 源码包含 `TypeInfo`、`ClassTypeInfo`、`EnumTypeInfo`、`FunctionInfo`、`ModifierInfo` 等运行期反射实现。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/`）
- [V] 官网 1.2.1 mac-aarch64 SDK 预编译 `modules/darwin_aarch64_cjnative/std/` **不含 `std.reflect.cjo`**；`import std.reflect.*` 在本机实测报 `can not find package 'std.reflect'`。运行期反射需自行从 `cangjie_runtime` 源码构建并部署，默认 SDK 不可用。（证据：`~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/`）
- [S] 官方开发指南《动态特性》描述 `TypeInfo.of(a)` / `TypeInfo.of<T>()` 等 API，对应源码版本而非默认预编译 SDK。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/Macro/` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/anno.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/ast/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/chir/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/` |
| `~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Java 注解处理器 / 反射` | `Cangjie 词法宏 / stdx.chir / 源码生成器` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md。

## 5. 相关文档

[ai-and-tooling.md](ai-and-tooling.md) · [concurrency-and-transactions.md](concurrency-and-transactions.md) · [data-formats-and-records.md](data-formats-and-records.md) · [hosts-and-runtime.md](hosts-and-runtime.md) · [kernel-core.md](kernel-core.md) · [network-and-protocols.md](network-and-protocols.md) · [persistence-and-orm.md](persistence-and-orm.md) · [platform-landscape.md](platform-landscape.md) · [query-rpc-dto.md](query-rpc-dto.md) · [remaining-modules.md](remaining-modules.md) · [resources-and-cache.md](resources-and-cache.md) · [reusable-modules.md](reusable-modules.md)
