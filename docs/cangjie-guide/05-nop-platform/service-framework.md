# 服务框架与 IoC

> 何时读我：设计 Cangjie 侧服务注册与依赖注入。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

默认 SDK 无运行期反射，Nop 的 Spring 风格 IoC 须改为编译期生成的构造注册表或显式 Container；服务生命周期与作用域通过注册表管理。

## 1. 本专题结论与 Cangjie 事实

- [V] `import std.reflect.*` 在 1.2.1 预编译 SDK 中不可用；因此 `Class.forName` 式动态装配不可行。
- [S] 词法宏 + 注解可在编译期扫描标记并生成 `register<Bean>()` 调用，实现类型安全的显式装配。
- [E] `feign4cj`/`rpc4cj` 提供声明式/二进制 RPC 客户端能力；`soulsoft_extensions_injection` 等社区容器需另行验证兼容性。

### 支撑事实

- [S] `cangjie_runtime/stdlib/libs/std/reflect` 源码包含 `TypeInfo`、`ClassTypeInfo`、`EnumTypeInfo`、`FunctionInfo`、`ModifierInfo` 等运行期反射实现。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/`）
- [V] 官网 1.2.1 mac-aarch64 SDK 预编译 `modules/darwin_aarch64_cjnative/std/` **不含 `std.reflect.cjo`**；`import std.reflect.*` 在本机实测报 `can not find package 'std.reflect'`。运行期反射需自行从 `cangjie_runtime` 源码构建并部署，默认 SDK 不可用。（证据：`~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/`）
- [S] 官方开发指南《动态特性》描述 `TypeInfo.of(a)` / `TypeInfo.of<T>()` 等 API，对应源码版本而非默认预编译 SDK。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md`）
- [S] 仓颉的词法宏在编译期对 token 流做变换，支持 `quote`/`splice`、语法节点 `Tokens`/`Token`、宏包定义与导入、错误诊断上报。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/Macro/`）
- [S] `std.ast` 提供 AST 节点类型，`stdx.chir` 提供 CHIR 构造/序列化/注解能力，是编译期代码生成（如元模型/反射清单生成）的落点。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/ast/、official/cangjie_stdx/src/stdx/chir/`）
- [S] 注解（annotation）通过 `@!` 自定义宏/注解实现，可携带编译期元数据；与运行期反射不同。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/anno.md`）
- [E] `j2cj`（Cangjie-SIG）是基于 AST 转换的 Java→Cangjie 源码转换工具，支持自定义 API 映射与 IDEA 插件，产出需人工复核。（证据：`~/sources/cangjie/extra/j2cj/README.md`）
- [E] `cjbind` 自动生成 C 头文件到 Cangjie FFI 声明；`cli-cj` v0.4.1 提供声明式 CLI 子命令/参数/帮助生成。（证据：`~/sources/cangjie/ecosystem/cjbind/README.md、extra/cli-cj/README.md`）
- [E] `CangjieMagic` 是基于 Cangjie 的 LLM Agent DSL，支持 MCP、Agent DSL 与任务规划；`quartz4cj` 对标 Quartz、`log-cj` 对标 logback、`eventbus4cj` 对标 GreenRobot EventBus。（证据：`~/sources/cangjie/extra/CangjieMagic/README.md、ecosystem/TPC-Resource/TPC-Compare.md`）
- [E] TPC-Resource 收录 149 个组件 URL；TPC-Compare 给出仓颉库与 Android/HarmonyOS 三方库的对标表。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md、ecosystem/TPC-Resource/TPC-Compare.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/TPC-Resource/TPC-Compare.md` |
| `~/sources/cangjie/ecosystem/cjbind/README.md` |
| `~/sources/cangjie/extra/cli-cj/README.md` |
| `~/sources/cangjie/extra/CangjieMagic/README.md` |
| `~/sources/cangjie/ecosystem/TPC-Resource/TPC-Compare.md` |
| `~/sources/cangjie/extra/j2cj/README.md` |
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
| `Spring ApplicationContext` | `Generated Container + 显式工厂函数` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/05-nop-platform/service-framework.md。

## 5. 相关文档

[ai-and-tooling.md](ai-and-tooling.md) · [concurrency-and-transactions.md](concurrency-and-transactions.md) · [data-formats-and-records.md](data-formats-and-records.md) · [hosts-and-runtime.md](hosts-and-runtime.md) · [kernel-core.md](kernel-core.md) · [model-first-and-codegen.md](model-first-and-codegen.md) · [network-and-protocols.md](network-and-protocols.md) · [persistence-and-orm.md](persistence-and-orm.md) · [platform-landscape.md](platform-landscape.md) · [query-rpc-dto.md](query-rpc-dto.md) · [remaining-modules.md](remaining-modules.md) · [resources-and-cache.md](resources-and-cache.md)
