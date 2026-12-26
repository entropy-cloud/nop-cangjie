# 协议解析与 MQTT 编解码

> 何时读我：实现 MQTT v3.1.1 帧编解码与 topic/ACL 校验。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

以 `Array<UInt8>` 承载字节流，剩余长度变长编码、QoS、topic 通配符与 PUBLISH 负载校验写成纯函数；同时可对照 `mqtt4cj`。

## 1. 本专题结论与 Cangjie 事实

- [V] `examples/prototypes/mqtt_codec` 实现帧编解码、错误类型与 topic 匹配原型。
- [E] `mqtt4cj` 对标 Eclipse Paho，适合客户端接入而非自定义 broker 语义。

### 支撑事实

- [S] `std.collection` 提供 `Array`、`ArrayList`、`HashMap`、`HashSet`、`LinkedList`、`Queue`、`Deque` 等；`std.collection.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/collection/`）
- [V] `ArrayList<Value>([...])` 构造、`for (v in vals)` 迭代、`xs.size` 访问均已实测。（证据：`docs/cangjie-guide/02-language/mutability-views-collections.md`）
- [S] `String` 是 UTF-8 编码的不可变序列，`ByteArray`/`Array<UInt8>` 表示字节；`StringBuilder` 用于增量拼接；`std.unicode` 提供 Unicode 属性支持。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/core/string.cj`）
- [V] 字符串插值写作 `"${expr}"`，整数字面量按上下文推断具体宽度；`std.convert` 提供 `parse`/`tryParse` 数值转换。（证据：`docs/cangjie-guide/02-language/strings-bytes-json-xml.md`）
- [S] C 互操作：`foreign func foo(...)` 声明 + `@C` 注解 + `inout`/`CPointer<T>`，由 `[ffi.c]` 配置链接库；支持回调与 C 头文件绑定生成工具 `cjbind`。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/FFI/cangjie-c.md`）
- [S] 多平台互操作仓库 `cangjie_multiplatform_interop` 提供 Java（JNI/CJVM）与 Objective-C（iOS）桥接；`std.interop.arkts` 面向鸿蒙 ArkTS。（证据：`~/sources/cangjie/official/cangjie_multiplatform_interop/`）
- [S] 跨平台 CJMP 使用 `--common-part-cjo`/`--output-type=chir` 生成公共 CHIR 层，再按平台分别编译。（证据：`~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/multiplatform/common_platform.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/FFI/cangjie-c.md` |
| `~/sources/cangjie/official/cangjie_docs/docs/dev-guide/source_zh_cn/multiplatform/common_platform.md` |
| `~/sources/cangjie/official/cangjie_multiplatform_interop/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/collection/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/core/string.cj` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../01-protocol-parsing.md。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [02-time-series.md](02-time-series.md) · [03-cep-rule-shadow.md](03-cep-rule-shadow.md) · [04-tenant-edge-throughput.md](04-tenant-edge-throughput.md) · [README.md](README.md) · [总路由](../index.md)
