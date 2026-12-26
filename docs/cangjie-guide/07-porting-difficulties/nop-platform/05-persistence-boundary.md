# 持久化边界

> 何时读我：设计 Nop DAO / EQL 到 CDBC 的落点。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

`std.database.sql` + `opengauss-driver` 提供真正的进程内数据库访问，无需走宿主进程边界；但 SQL 方言差异与连接池配置仍需在适配层收敛。

## 1. 本专题结论与 Cangjie 事实

- [S] `std.database.sql` 含 `PreparedStatement`、`ResultSet`、`PooledDatasource`。
- [E] `opengauss-driver` 纯仓颉实现 openGauss/PostgreSQL 协议，版本 v1.0.2；需核对与 cjc 1.2.1 的兼容性。
- [V] `examples/prototypes/eql_subset` 编译 EQL 子集为 `SqlDesc` 并生成参数化 SQL。

### 支撑事实

- [E] `opengauss-driver` v1.0.2（cjpm 内 1.1.0）纯 Cangjie 实现 openGauss/PostgreSQL 驱动，包含 Proto3/Pgconn/Driver/Sqlpool。（证据：`~/sources/cangjie/ecosystem/opengauss-driver/README.md`）
- [E] `mysqlclient-ffi` 提供 MySQL 客户端；`redis-sdk` 兼容 Jedis 语义、支持 RESP2/RESP3、哨兵与集群；`odbc4cj` 提供 ODBC。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] `dataORM4cj` 面向 OHOS 的端侧 ORM；`kv4cj` 基于 mmap 的高性能 KV；`simplekv`/`sqlsharp` 为社区扩展。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [S] `std.regex` 提供正则；`std.ast` 与编译器源码 `cangjie_compiler/src/lexer`、`parser` 提供词法/语法实现参考。（证据：`~/sources/cangjie/official/cangjie_compiler/README_zh.md`）
- [S] `stdx.syntax` 提供语法/词法相关工具；`stdx.chir` 提供 CHIR IR 构造与序列化。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/`）
- [E] `commonmark4cj`（Markdown）、`html4cj`（HTML/jsoup 对标）、`prism4cj`（语法高亮）、`xml_stream`（StAX）构成解析生态。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）
- [E] 社区 `tree-sitter-cangjie` 为 tree-sitter 提供 Cangjie 语法（非本仓库克隆，见生态目录索引）。（证据：`~/sources/cangjie/ecosystem/TPC-Resource/README.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/ecosystem/TPC-Resource/README.md` |
| `~/sources/cangjie/ecosystem/opengauss-driver/README.md` |
| `~/sources/cangjie/official/cangjie_compiler/README_zh.md` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/syntax/` |

## 3. 移植映射表

| 源侧（Java / TS / Nop / MoonBit） | Cangjie 侧 |
| --- | --- |
| `JDBC / MyBatis` | `CDBC + opengauss-driver + 显式映射` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/.../05-persistence-boundary.md（MoonBit 需宿主边界，Cangjie 可本地直连）。

## 5. 相关文档

[专题目录](README.md) · [00-inventory.md](00-inventory.md) · [01-error-model.md](01-error-model.md) · [02-no-reflection.md](02-no-reflection.md) · [03-value-and-numeric-model.md](03-value-and-numeric-model.md) · [04-concurrency-and-transactions.md](04-concurrency-and-transactions.md) · [06-language-frontend.md](06-language-frontend.md) · [07-serialization-and-resources.md](07-serialization-and-resources.md) · [README.md](README.md) · [总路由](../index.md)
