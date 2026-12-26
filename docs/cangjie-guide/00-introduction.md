# 仓颉使用介绍（移植视角）

> 何时读我：第一次在本工作区写 Cangjie，或需要 5 分钟的语言/生态总览。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

Cangjie（仓颉）是华为开源的静态强类型多范式语言，CJNative 直接产出原生二进制，CJVM 面向虚拟机；与 MoonBit 的 ML 系表达式风格不同，Cangjie 更接近 Java/Kotlin/Swift 的面向对象 + 函数式混合范式，因此对 Nop 的 Java 代码库具有更低的语法与心智迁移成本。

## 1. 本专题结论与 Cangjie 事实

- [V] 一分钟工具链：`source ~/sources/cangjie/sdk/cangjie/envsetup.sh` → `cjc --version`（1.2.1 cjnative）→ `cjpm build` → `cjpm test` → `cjpm run`。
- [S] 源码语料：`~/sources/cangjie` 包含 13 个官方仓库、60 个 Cangjie-TPC 生态库、J2CJ/CangjieMagic/cli-cj 等扩展与 1.2.1 SDK。
- [V] 与 MoonBit 最大的事实差异：Cangjie 默认 SDK 不含 `std.reflect.cjo`，运行期反射不可直接使用；但具备词法宏、注解、`std.deriving` 和 `stdx.chir` 编译期代码生成能力。
- [S] 标准库已内置 `std.database.sql`（CDBC）、`std.sync`、`std.regex`、`std.unittest`；HTTP/WebSocket/TLS 位于 `stdx.net.http`/`stdx.net.tls`，需构建 stdx。

### 支撑事实

- [S] 仓颉是用于全场景应用开发的静态强类型、多范式语言，兼顾开发效率与运行性能；支持函数式、命令式、面向对象与声明式 UI/EDSL。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [S] 双后端：CJNative 编译为原生二进制；CJVM 编译为字节码在虚拟机运行（当前 CJVM 仅 Linux SDK 提供，本机 1.2.1 SDK 为 `cjnative`, `aarch64-apple-darwin`）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [S] 自动内存管理（GC）+ 运行时数组越界/溢出检查；抢占式 M:N 用户态轻量线程；词法宏、尾随 lambda、属性与操作符重载支持 EDSL。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [V] 工具链版本：`cjc`/`cjpm` 1.2.1；`cjfmt`/`cjlint`/`cjdb`/`cjcov`/`cjprof`/`LSPServer` 位于 `tools/bin`；激活用 `source ~/sources/cangjie/sdk/cangjie/envsetup.sh`。（证据：`~/sources/cangjie/sdk/cangjie/envsetup.sh`）
- [V] 根包构建与测试已实测：`cjpm build`、`cjpm test`（`std.unittest` 的 `@Test` 宏）。（证据：`docs/context/project-context.md`）
- [S] `cjpm` 子命令：init / check / update / tree / build / run / test / bench / clean / bundle / publish / install / uninstall。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [V] `cjpm.toml` 的 `output-type` 在 1.2.1 实际取值是 `static` / `dynamic` / `executable`（官方文档中的 `staticlib` 会报 `the 'output-type' field ... is wrong`）。（证据：`docs/context/project-context.md`）
- [V] `cjpm` 构建的模块要求包声明名与 `cjpm.toml` 的 `name` 一致；`package main` 非法（`main` 是关键字），入口文件可不写 `package` 直接用 `cjc` 编译。（证据：`docs/cangjie-guide/03-engineering/packages-and-build.md`）
- [S] `cjpm.toml` 支持 `[workspace]`（members / build-members / test-members）或 `[package]`，两者互斥；支持 `[dependencies]`（`path`/`git`）、`[ffi.c]`、`[profile]`、`[target.<triple>]`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md`）
- [S] `cjc` 支持 `--experimental --enable-local-mode`（实验性 local mode / 模态类型），与跨平台 CJMP、增量编译、mock 不兼容。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/modal_type/modal_overview.md`）
- [S] 基础类型：`Int8/16/32/64`、`UInt8/16/32/64`、`Float32/64`、`Bool`、`Rune`、`String`、`Unit`、`Nothing`；`Byte` 是 `UInt8` 别名。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/`）
- [S] `class` 引用类型可继承；`struct` 值类型不可继承；`interface` 支持子类型多态与默认实现；`enum` 是代数数据类型（ADT），支持递归与 `...` 非穷尽构造器。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md`）
- [V] `enum` 构造器参数是位置参数，不支持 MoonBit 风格的具名标签；`Bool`、`Int` 等内置类型名是关键字，同名构造器须反引号转义或改名（如 `BoolVal`/`IntVal`）。（证据：`docs/cangjie-guide/02-language/types-and-patterns.md`）
- [S] `match (expr) { case Pat => ... }` 要求穷尽；支持通配符、绑定、枚举解构、类型模式与守卫。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md`）
- [S] `extension` 可为已有类型添加成员函数/属性或实现接口（extension visibility 与包边界相关）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md`）
- [S] `stdx.net.http` 提供 HTTP/1.1 与 HTTP/2 的 client/server、WebSocket、HPACK、连接池、Cookie、TLS；是官方扩展库而非预编译 `std`。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/`）
- [S] `std.database.sql` 提供 `Driver`/`DriverManager`/`Connection`/`Statement`/`PreparedStatement`/`ResultSet`/`PooledDatasource`/`Transaction` 抽象（CDBC，对标 JDBC）。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/`）
- [S] `std.net` 提供 socket/DNS/IP 地址；`stdx.net.tls` 提供 TLS。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/、official/cangjie_stdx/src/stdx/net/tls/`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/compile_and_build/cjpm_usage.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/modal_type/modal_overview.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/tls/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/` |
| `~/sources/cangjie/sdk/cangjie/envsetup.sh` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `Java class / interface / enum` | `Cangjie class / interface / enum（语法接近，enum 为 ADT）` |
| `checked exception + NopException` | `Exception 层次 + try/catch/finally（非 checked）` |
| `Spring IoC / 反射` | `宏 + 注解 + 显式注册表（默认 SDK 无 reflect.cjo）` |
| `JDBC / MyBatis` | `std.database.sql (CDBC) + opengauss-driver` |
| `Jackson / XML / YAML` | `cjfast_json + xml_stream + yaml4cj` |
| `JUnit / Mockito` | `std.unittest @Test/@Assert + mock` |
| `Maven / Gradle` | `cjpm.toml + pkg.cangjie-lang.cn` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/00-introduction.md：保留总览、一分钟工具链、社区生态速览、移植心智模型与证据等级标记；技术事实全部替换为 Cangjie 源码与本机实测。

## 5. 相关文档

[专题目录](README.md) · [README.md](README.md) · [index.md](index.md)
