# 默认 SDK 无反射与编译期替代

> 何时读我：评估 IoC、序列化与表达式引擎的动态元数据需求。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

这是 Cangjie 与 Java 迁移最关键的差异：官方源码含 `std.reflect`，但 1.2.1 预编译 SDK 未附带 `std.reflect.cjo`；因此默认工具链下运行期反射不可用，须以编译期宏/注解/生成器或显式注册表替代。

## 1. 本专题结论与 Cangjie 事实

- [V] `import std.reflect.*` 实测报 `can not find package 'std.reflect'`；`sdk/cangjie/modules/darwin_aarch64_cjnative/std/` 无 `std.reflect.cjo`。
- [S] `cangjie_runtime/stdlib/libs/std/reflect` 提供 `TypeInfo`/`ClassTypeInfo`/`EnumTypeInfo` 源码；若自行构建标准库可启用，但跨 SDK 分发与部署成本需单独评估。
- [S] 替代路径：词法宏 + 注解生成 `register()` 代码、`stdx.chir` 编译期元数据、或外部生成器产出 `.cj` 注册表。
- [V] `examples/audit_probes/pb1_*` 与 `examples/prototypes/porting_verify/no_reflection` 给出显式 BeanOps 注册表原型。

### 支撑事实

- [S] `cangjie_runtime/stdlib/libs/std/reflect` 源码包含 `TypeInfo`、`ClassTypeInfo`、`EnumTypeInfo`、`FunctionInfo`、`ModifierInfo` 等运行期反射实现。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/`）
- [V] 官网 1.2.1 mac-aarch64 SDK 预编译 `modules/darwin_aarch64_cjnative/std/` **不含 `std.reflect.cjo`**；`import std.reflect.*` 在本机实测报 `can not find package 'std.reflect'`。运行期反射需自行从 `cangjie_runtime` 源码构建并部署，默认 SDK 不可用。（证据：`~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/`）
- [S] 官方开发指南《动态特性》描述 `TypeInfo.of(a)` / `TypeInfo.of<T>()` 等 API，对应源码版本而非默认预编译 SDK。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md`）
- [S] 仓颉的词法宏在编译期对 token 流做变换，支持 `quote`/`splice`、语法节点 `Tokens`/`Token`、宏包定义与导入、错误诊断上报。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/Macro/`）
- [S] `std.ast` 提供 AST 节点类型，`stdx.chir` 提供 CHIR 构造/序列化/注解能力，是编译期代码生成（如元模型/反射清单生成）的落点。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/ast/、official/cangjie_stdx/src/stdx/chir/`）
- [S] 注解（annotation）通过 `@!` 自定义宏/注解实现，可携带编译期元数据；与运行期反射不同。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/anno.md`）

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
| `Java Class.forName / 反射` | `编译期生成注册表 / 显式 BeanOps` |
| `Jackson 反射序列化` | `生成 toJson/fromJson 或 stdx.serialization` |

## 4. 与 nop-moonbit 的对齐

文件名对齐 nop-moonbit/.../02-no-reflection.md，但结论基于本机 SDK 实测；若后续启用自构建 reflect 标准库，需另立 issue 修订。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [01-error-model.md](01-error-model.md) · [03-value-and-numeric-model.md](03-value-and-numeric-model.md) · [04-concurrency-and-transactions.md](04-concurrency-and-transactions.md) · [05-persistence-boundary.md](05-persistence-boundary.md) · [06-language-frontend.md](06-language-frontend.md) · [07-serialization-and-resources.md](07-serialization-and-resources.md) · [README.md](README.md) · [总路由](../index.md)
