# GraphQL 查询执行器

> 何时读我：实现 query/mutation 解析、校验与 ResolverRegistry。
> 证据等级：**[V]** 本仓库实测（Cangjie 1.2.1 `cjnative`）· **[S]** 官方源码/文档 · **[E]** 生态库源码 · **[U]** 未验证。一手语料根：`~/sources/cangjie`。

查询文档解析 → schema 校验 → resolver 分派 → 结果组装；`ResolverRegistry` 用显式 `HashMap<String, Resolver>` 实现，不依赖反射。

## 1. 本专题结论与 Cangjie 事实

- [V] `examples/web/graphql_exec` 提供 query 文档、校验、注册表与执行器原型；对应 nop-moonbit WI10。
- [S] 参数与返回值的动态字段访问通过 `Value` 谱系与显式字段表完成，规避默认 SDK 无反射的限制。

### 支撑事实

- [S] `stdx.net.http` 提供 HTTP/1.1 与 HTTP/2 的 client/server、WebSocket、HPACK、连接池、Cookie、TLS；是官方扩展库而非预编译 `std`。（证据：`~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/`）
- [S] `std.database.sql` 提供 `Driver`/`DriverManager`/`Connection`/`Statement`/`PreparedStatement`/`ResultSet`/`PooledDatasource`/`Transaction` 抽象（CDBC，对标 JDBC）。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/`）
- [S] `std.net` 提供 socket/DNS/IP 地址；`stdx.net.tls` 提供 TLS。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/、official/cangjie_stdx/src/stdx/net/tls/`）
- [S] `std.collection` 提供 `Array`、`ArrayList`、`HashMap`、`HashSet`、`LinkedList`、`Queue`、`Deque` 等；`std.collection.concurrent` 提供并发集合。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/collection/`）
- [V] `ArrayList<Value>([...])` 构造、`for (v in vals)` 迭代、`xs.size` 访问均已实测。（证据：`docs/cangjie-guide/02-language/mutability-views-collections.md`）
- [S] `String` 是 UTF-8 编码的不可变序列，`ByteArray`/`Array<UInt8>` 表示字节；`StringBuilder` 用于增量拼接；`std.unicode` 提供 Unicode 属性支持。（证据：`~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/core/string.cj`）
- [V] 字符串插值写作 `"${expr}"`，整数字面量按上下文推断具体宽度；`std.convert` 提供 `parse`/`tryParse` 数值转换。（证据：`docs/cangjie-guide/02-language/strings-bytes-json-xml.md`）

## 2. 一手源码证据索引

| 证据路径（相对 `~/sources/cangjie`） |
| --- |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/collection/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/core/string.cj` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/database/sql/` |
| `~/sources/cangjie/official/cangjie_runtime/stdlib/libs/std/net/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/tls/` |
| `~/sources/cangjie/official/cangjie_stdx/src/stdx/net/http/` |

## 4. 与 nop-moonbit 的对齐

对齐 nop-moonbit/docs/moonbit-guide/08-web-frameworks/10-graphql-exec.md。

## 5. 相关文档

[00-index.md](00-index.md) · [01-ecosystem-matrix.md](01-ecosystem-matrix.md) · [02-server-models.md](02-server-models.md) · [03-data-access.md](03-data-access.md) · [04-graphql-orm-status.md](04-graphql-orm-status.md) · [05-recommended-architecture.md](05-recommended-architecture.md) · [06-minimal-http.md](06-minimal-http.md) · [07-pg-crud.md](07-pg-crud.md) · [08-fullstack-notes.md](08-fullstack-notes.md) · [09-graphql-schema.md](09-graphql-schema.md) · [11-closeout.md](11-closeout.md) · [总路由](../index.md)
