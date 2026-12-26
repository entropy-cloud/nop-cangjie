# IoT 源码清单

> 何时读我：盘点 nop-app-iot 的协议、时序与规则模块。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

源仓 `~/app/nop-app-iot`；协议编解码、时序聚合与规则计算是可迁移核心，设备接入保留既有 broker。

## 1. 本专题结论与 Cangjie 事实

- [E] `mqtt4cj`、`hyperion`、`net4cj` 提供网络与协议基础。
- [V] `examples/prototypes/mqtt_codec` 与 `ts_query` 对齐验证。

### 支撑事实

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

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../00-inventory.md。

## 5. 相关文档

[专题目录](README.md) · [01-protocol-parsing.md](01-protocol-parsing.md) · [02-time-series.md](02-time-series.md) · [03-cep-rule-shadow.md](03-cep-rule-shadow.md) · [04-tenant-edge-throughput.md](04-tenant-edge-throughput.md) · [README.md](README.md) · [总路由](../index.md)
