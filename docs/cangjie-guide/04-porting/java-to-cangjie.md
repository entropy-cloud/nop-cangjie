# Java 到 Cangjie 移植手册

> 何时读我：把 nop-entropy 的 Java 模块迁移到 Cangjie。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie 与 Java 同属类/接口/泛型 + GC 范式，迁移成本低于 ML 系语言；`j2cj` 可自动转换大量样板，但反射、注解处理、ANTLR 生成代码与动态代理必须人工裁决。

## 1. 本专题结论与 Cangjie 事实

- [E] `j2cj` 基于 AST 转换并支持自定义 API 映射，官方明确要求转换结果人工复核。
- [V] 默认 SDK 无 `std.reflect.cjo`：依赖运行期反射的 IoC/序列化/表达式引擎不能直接平移，须转为宏/注解生成或显式注册表。
- [S] `std.database.sql` 对标 JDBC；`org.springframework.jdbc` 等可映射到 CDBC + `opengauss-driver`。
- [S] Java checked exception 转为非 checked Exception，需在公共 API 文档明确错误契约。

### 支撑事实

- [E] `j2cj`（Cangjie-SIG）是基于 AST 转换的 Java→Cangjie 源码转换工具，支持自定义 API 映射与 IDEA 插件，产出需人工复核。（证据：`~/sources/cangjie/extra/j2cj/README.md`）
- [E] `cjbind` 自动生成 C 头文件到 Cangjie FFI 声明；`cli-cj` v0.4.1 提供声明式 CLI 子命令/参数/帮助生成。（证据：`~/sources/cangjie/ecosystem/cjbind/README.md、extra/cli-cj/README.md`）
- [E] `CangjieMagic` 是基于 Cangjie 的 LLM Agent DSL，支持 MCP、Agent DSL 与任务规划；`quartz4cj` 对标 Quartz、`log-cj` 对标 logback、`eventbus4cj` 对标 GreenRobot EventBus。（证据：`~/sources/cangjie/extra/CangjieMagic/README.md、ecosystem/TPC-Resource/TPC-Compare.md`）
- [E] TPC-Resource 收录 149 个组件 URL；TPC-Compare 给出仓颉库与 Android/HarmonyOS 三方库的对标表。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md、ecosystem/TPC-Resource/TPC-Compare.md`）
- [S] 异常分层：`Error` 描述运行时系统内部错误/资源耗尽（不可继承）；`Exception` 描述逻辑/IO 错误，可继承自定义；提供 `message`、`causedBy`、`toString()`、`printStackTrace()`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/exception_overview.md`）
- [S] `try { } catch (e: ExceptionType) { } finally { }`；异常非 checked，编译器不要求逐层声明或捕获，与 MoonBit 的 `raise`/`suberror` checked error 模型根本不同。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/handle.md`）
- [S] `Option<T>` / `?T` 与 `?` 传播算子用于可空值；`getOrThrow()` 在缺失时将 Option 转为异常。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/option_type.md`）
- [V] 自定义 `open class NopException <: Exception` + `try/catch` + `throw` 实测通过；Nop 的 `NopException` 错误码谱系可用异常包装保留 code/message/causedBy。（证据：`docs/cangjie-guide/07-porting-difficulties/nop-platform/01-error-model.md`）
- [S] `cangjie_runtime/stdlib/libs/std/reflect` 源码包含 `TypeInfo`、`ClassTypeInfo`、`EnumTypeInfo`、`FunctionInfo`、`ModifierInfo` 等运行期反射实现。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/`）
- [V] 官网 1.2.1 mac-aarch64 SDK 预编译 `modules/darwin_aarch64_cjnative/std/` **不含 `std.reflect.cjo`**；`import std.reflect.*` 在本机实测报 `can not find package 'std.reflect'`。运行期反射需自行从 `cangjie_runtime` 源码构建并部署，默认 SDK 不可用。（证据：`~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/`）
- [S] 官方开发指南《动态特性》描述 `TypeInfo.of(a)` / `TypeInfo.of<T>()` 等 API，对应源码版本而非默认预编译 SDK。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md`）
- [S] `stdx.net.http` 提供 HTTP/1.1 与 HTTP/2 的 client/server、WebSocket、HPACK、连接池、Cookie、TLS；是官方扩展库而非预编译 `std`。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/`）
- [S] `std.database.sql` 提供 `Driver`/`DriverManager`/`Connection`/`Statement`/`PreparedStatement`/`ResultSet`/`PooledDatasource`/`Transaction` 抽象（CDBC，对标 JDBC）。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/`）
- [S] `std.net` 提供 socket/DNS/IP 地址；`stdx.net.tls` 提供 TLS。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/、official/cangjie_stdx/src/stdx/net/tls/`）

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
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/option_type.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/exception_overview.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/error_handle/handle.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/tls/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/` |
| `~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Spring IoC / @Component` | `编译期生成 + 显式 Container 注册表` |
| `Jackson @JsonSerialize` | `@! 派生宏 / stdx.serialization` |
| `JDBC / Druid` | `std.database.sql + opengauss-driver + pool` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/04-porting/java-to-moonbit.md。

## 5. 相关文档

[nop-xlang-flux-mapping.md](nop-xlang-flux-mapping.md) · [ts-react-to-cangjie.md](ts-react-to-cangjie.md) · [总路由](../index.md)
