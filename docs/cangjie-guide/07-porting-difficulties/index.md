# 迁移难点总索引

> 何时读我：查找四个源项目与平台层的迁移难点结论。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

与 nop-moonbit 相同，迁移难点按 nop-platform / nop-chaos-flux / nop-app-erp / nop-app-iot 四个源项目分层调研；结论按「语言事实 → 影响 → 方案 → 原型证据 → 未决」组织。

## 1. 本专题结论与 Cangjie 事实

- Cangjie 与 MoonBit 的关键差异改变了多个难点判定：异常为 unchecked、具备 M:N 轻量线程与 CDBC、C FFI 成熟，但默认 SDK 无 `std.reflect.cjo`、stdx/TPC 需独立构建且版本与 cjc 兼容性不一。
- 每条难点与 `docs/roadmaps/porting-difficulties-roadmap.md` 的工作项和 `examples/prototypes/porting_verify/` 的验证向量一一对应。

### 支撑事实

- [S] 仓颉是用于全场景应用开发的静态强类型、多范式语言，兼顾开发效率与运行性能；支持函数式、命令式、面向对象与声明式 UI/EDSL。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [S] 双后端：CJNative 编译为原生二进制；CJVM 编译为字节码在虚拟机运行（当前 CJVM 仅 Linux SDK 提供，本机 1.2.1 SDK 为 `cjnative`, `aarch64-apple-darwin`）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [S] 自动内存管理（GC）+ 运行时数组越界/溢出检查；抢占式 M:N 用户态轻量线程；词法宏、尾随 lambda、属性与操作符重载支持 EDSL。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md`）
- [V] 工具链版本：`cjc`/`cjpm` 1.2.1；`cjfmt`/`cjlint`/`cjdb`/`cjcov`/`cjprof`/`LSPServer` 位于 `tools/bin`；激活用 `source ~/sources/cangjie/sdk/cangjie/envsetup.sh`。（证据：`~/sources/cangjie/sdk/cangjie/envsetup.sh`）
- [V] 根包构建与测试已实测：`cjpm build`、`cjpm test`（`std.unittest` 的 `@Test` 宏）。（证据：`docs/context/project-context.md`）
- [S] `cangjie_runtime/stdlib/libs/std/reflect` 源码包含 `TypeInfo`、`ClassTypeInfo`、`EnumTypeInfo`、`FunctionInfo`、`ModifierInfo` 等运行期反射实现。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/`）
- [V] 官网 1.2.1 mac-aarch64 SDK 预编译 `modules/darwin_aarch64_cjnative/std/` **不含 `std.reflect.cjo`**；`import std.reflect.*` 在本机实测报 `can not find package 'std.reflect'`。运行期反射需自行从 `cangjie_runtime` 源码构建并部署，默认 SDK 不可用。（证据：`~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/`）
- [S] 官方开发指南《动态特性》描述 `TypeInfo.of(a)` / `TypeInfo.of<T>()` 等 API，对应源码版本而非默认预编译 SDK。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/first_understanding/basic.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/` |
| `~/sources/cangjie/sdk/cangjie/envsetup.sh` |
| `~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/07-porting-difficulties/index.md。

## 5. 相关文档

[template.md](template.md) · [总路由](../index.md)
