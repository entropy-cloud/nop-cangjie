# 业务领域惯用法

> 何时读我：把 Nop 的实体/聚合/领域服务映射到 Cangjie。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

实体与聚合用 `class`/`struct`，值对象用 `struct`，领域服务用显式接口与注册表；摩尔定律式的反射动态装配改为编译期生成。

## 1. 本专题结论与 Cangjie 事实

- [S] `class` 支持继承与 `open`/`sealed`/`abstract`；`struct` 为值类型且不可继承，适合金额/数量等概念。
- [V] 默认 SDK 无反射，领域对象的序列化与 DTO 映射应显式生成或编写转换器。

### 支撑事实

- [S] 基础类型：`Int8/16/32/64`、`UInt8/16/32/64`、`Float32/64`、`Bool`、`Rune`、`String`、`Unit`、`Nothing`；`Byte` 是 `UInt8` 别名。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/`）
- [S] `class` 引用类型可继承；`struct` 值类型不可继承；`interface` 支持子类型多态与默认实现；`enum` 是代数数据类型（ADT），支持递归与 `...` 非穷尽构造器。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md`）
- [V] `enum` 构造器参数是位置参数，不支持 MoonBit 风格的具名标签；`Bool`、`Int` 等内置类型名是关键字，同名构造器须反引号转义或改名（如 `BoolVal`/`IntVal`）。（证据：`docs/cangjie-guide/02-language/types-and-patterns.md`）
- [S] `match (expr) { case Pat => ... }` 要求穷尽；支持通配符、绑定、枚举解构、类型模式与守卫。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md`）
- [S] `extension` 可为已有类型添加成员函数/属性或实现接口（extension visibility 与包边界相关）。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md`）
- [S] `cangjie_runtime/stdlib/libs/std/reflect` 源码包含 `TypeInfo`、`ClassTypeInfo`、`EnumTypeInfo`、`FunctionInfo`、`ModifierInfo` 等运行期反射实现。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/`）
- [V] 官网 1.2.1 mac-aarch64 SDK 预编译 `modules/darwin_aarch64_cjnative/std/` **不含 `std.reflect.cjo`**；`import std.reflect.*` 在本机实测报 `can not find package 'std.reflect'`。运行期反射需自行从 `cangjie_runtime` 源码构建并部署，默认 SDK 不可用。（证据：`~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/`）
- [S] 官方开发指南《动态特性》描述 `TypeInfo.of(a)` / `TypeInfo.of<T>()` 等 API，对应源码版本而非默认预编译 SDK。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/basic_data_type/` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/class_and_interface/class.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/enum_and_pattern_match/match.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/extension/extend_overview.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/reflect_and_annotation/dynamic_feature.md` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/reflect/` |
| `~/sources/cangjie/sdk/cangjie/modules/darwin_aarch64_cjnative/std/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/06-applications/biz-domain-idioms.md。

## 5. 相关文档

[app-project-common.md](app-project-common.md) · [erp-landscape.md](erp-landscape.md) · [frontend-rendering.md](frontend-rendering.md) · [iot-landscape.md](iot-landscape.md) · [总路由](../index.md)
