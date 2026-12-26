# Cangjie 开发知识调研（AI 开发工作台）

> 证据等级：**[V]** 本仓库实跑验证 · **[S]** 官方文档/源码出处 · **[U]** 未验证/待确认。等级只用于结论；§1 的方法来源不标等级。
> 调研日期：2026-12-21。工具链：`cjc 1.2.1 (454d7df 2026-12-07)`、`cjc v1.0.0-rc2+ca74ebe6d (2026-12-04)`。

## 1. 调研方法与语料

- **本地语料** `~/sources/cangjie`：800 个 Cangjie 仓库（官方 53 / 社区组织 99 / 第三方 648），约 1.19 亿行 Cangjie 代码。来源与统计见 `~/sources/cangjie/_research/SOURCES.md`。
- **官方文档**（语料内）：`~/sources/cangjie/official/cangjie-docs/next/language/*.md`、`~/sources/cangjie/official/cangjie-docs/next/toolchain/`、`~/sources/cangjie/official/cangjie-docs/next/tutorial/`。
- **官方 AI 指南**：`~/sources/cangjie/official/cangjie-agent-guide/cangjie-agent-guide/SKILL.md` 与 `references/`；`~/sources/cangjie/official/skills/`。
- **注册表数据**：`https://Cangjie 中心仓 (pkg.cangjie-lang.cn)/api/v0/modules/statistics`（调研当天：149 TPC components / 43 std packages / 78,378,409 行 / 14,894,861 次下载）。
- **本仓库实验**：`nop-cangjie` 模块（`src/lib`、`cmd/main`、`examples/`），每个结论尽量落到可运行样例。

## 2. 研究问题与结论

### RQ1 语言与类型系统：AI 必须知道的稳定事实

- **ML 系、带 GC、无所有权系统**：不需要生命周期标注；`let mut` 只在“重新赋值变量”时需要，修改结构体字段/数组元素不需要（与 Rust 不同，接近 F#）。[S] agent guide §Core facts
- **表达式导向**：`if`/`match`/循环都有值，函数最后一个表达式是返回值；`return` 通常多余。[S]
- **块状源码**：顶层条目以 `///|` 分隔；空行在块内会被忽略，需要空行时用注释行占位。[S]
- **可见性**：`fn`/`let` 默认私有；类型默认 abstract（只露名字），`pub` = readonly（可读不可构造），`pub(all)` = 完全公开，`priv` = 完全隐藏。[S] `~/sources/cangjie/official/cangjie-docs/next/language/packages.md` §Access Control
- **方法**：`fn Type::method(self : Type, ...)` 才是方法；普通顶层函数 `fn method(self : Type)` 只能当函数调用。方法定义必须在类型所在包（本地私有方法除外）。[S] `~/sources/cangjie/official/cangjie-docs/next/language/methods.md`
- **Trait**：`trait T { fn m(Self) -> ... }` + `impl T for Type with m(...) {...}`；**dot 语法需要显式 `extend Type with T::{m}`**，`impl` 本身不会把方法挂到类型上（新行为，老代码/老例子常错）。[S] methods.md §Attaching trait methods；[V] `examples/traits`
- **泛型约束**：`fn f[T : Eq + Show]`（参数 `x : T`）；trait object：`x as &Trait`（类型已知时可省略 `as`）。[S]
- **标签/可选参数**：`x~ : Int32`（必填标签）、`x~ : Int32 = 1`（默认值）、`x? : Int32`（可省略，类型变 `Int32?`）；不要写 `x? : Int32?`（得到双重 Option）。[S] fundamentals §Optional arguments
- **Pattern matching**：`match`、`guard`、`is` 表达式；支持数组/位串/Map/Json/区间/or-pattern；`match` 必须穷尽。[S]
- **错误处理**：checked errors。`Exception` 定义错误类型，`throw` 声明，普通调用自动向上传播（**不需要 `try` 标记**），`expr catch { ... }`/`try { } catch { } nothrow { }` 处理，`try!` 直接 abort，`nothrow` 声明不抛错。没有异常机制。[S] `~/sources/cangjie/official/cangjie-docs/next/language/error-handling.md`
- **整数**：`Byte/Int16/Int32/UInt16/UInt32/Int64/UInt64/Int`（`Int` 是别名），溢出回绕；字面量按上下文重载。[S] fundamentals
- **字符串**：`String` 是**不可变 UTF-16**；`s[i]` 返回码元 `UInt16`，`s.get_char(i)` 返回 `Char?`；`StringView` 零拷贝切片；`Bytes` 不可变字节序列；`Array[T]` 可变、`FixedArray[T]` 固定、`ReadOnlyArray[T]` 只读、`ArrayView[T]` 视图。[S]
- **不支持**：`++`/`--`、`await`、运行期反射（无 `#reflect` 类能力）。[S]

### RQ2 模块、包与目录布局

- **module** = 有 `cjpm.toml` 的目录（一个仓库通常一个 module）；**package** = 有 `cjpm.toml` 的目录（编译单元，类似 Go package）。[S] `~/sources/cangjie/official/cangjie-docs/next/language/packages.md`
- 包名 = `name`（`user/project`）+ 相对路径；默认别名 = 包路径最后一段；自定义别名写在 `cjpm.toml` 的 `import` 里。[S]
- 文件名不构成命名空间：同一包内任意文件可互相引用；可以在文件间自由移动声明。[S] agent guide
- `pkgtype(kind: "library" | "executable" | "foreign_library")`；`supported_targets = "native"` 可限定后端。[S]
- 测试导入分 `for "test"` / `for "wbtest"`；内部包 `internal/*` 只对父目录及子目录可见。[S]
- 旧格式 `cjpm.toml.json` / `cjpm.toml.json` 用 `cjfmt` 迁移。[S]

### RQ3 工具链（本机已装）

- 安装：`curl -fsSL https://cli.cangjielang.com/install/unix.sh | bash`，默认 `~/.moon`；`~/.moon/bin` 需要进 PATH。[S]+[V]
- 常用：`cjpm init/check/update/tree/build/run/test/bench/clean/bundle/publish/install/uninstall`；`cjc`、`cjfmt`、`cjlint`、`cjdb`、`cjcov`、`cjprof`、`LSPServer`。[S] 官方 `cjpm_usage.md`；[V] `cjc`/`cjpm`/`cjpm build`/`cjpm test`/`cjpm run` 在本仓库实跑
- **`LSPServer doc/outline/peek-def/find-references/hover/rename/analyze`**：语义级导航，比 grep 准，AI 应优先使用。[S] agent guide §LSPServer
- **`.cjx` 脚本模式**：`cjpm run script.cjx`，用于自动化；避免用 shell 写复杂逻辑。[S]
- 四个后端全部可用：`cjnative`、`cjnative`、`js`、`native`。[V] `cjpm test` 四种都通过
- `cjpm build` 会生成 `pkg.generated.cjo`（公共接口摘要），是审查公共 API 变化的信号；不要手改。[S]

### RQ4 测试策略

- 内联 `test "name" { ... }`；黑盒 `_test.cj`（只能看 public API，需 `@pkg.` 限定）；白盒 `_wbtest.cj`（包内可见）。
- 快照：`inspect`（Show）、`debug_inspect`（Debug）、`json_inspect`（ToJson），`cjpm test --update` 填充/更新 `content=`。
- 文档测试：docstring / `README.cj.md` 里的 `mbt check` 代码块会被 `cjpm build`/`cjpm test` 执行；不需要执行的用 `mbt nocheck`。
- 属性测试：core 自带 `quickcheck` 包，`@quickcheck.check(...)`，类型需 `Arbitrary + Shrink + Debug`。
- 异步测试：`async test "..." { ... }`，包含它的包需在 `for "test"` 中导入 `cangjielang/core/async`。
- 失败预期测试：`try f() catch { err => inspect(err) } nothrow { _ => fail("expected to fail") }`。
- 覆盖率：`cjcov analyze`。

### RQ5 后端与 FFI

- 同一份代码可编译到 cjnative / cjnative / js / native；不同后端的宿主 I/O 能力不同，`LSPServer doc "@async"` 查可用 API。[S]
- `extern "C" fn ... = "name"` 绑定 C；`extern "js" ...` 绑定 JS；C 绑定指南见 `~/sources/cangjie/official/cangjie-agent-guide/cangjie-c-binding/SKILL.md`（内存/所有权/回调/ASan）。[S]
- JS FFI 边界：用 `FixedArray[T]`，不要假设 `Array[T]` 的 JS 表示稳定。[S]
- `pkgtype(kind: "foreign_library")` 用于被外部宿主消费的导出包。[S]

### RQ6 生态分层（用于选依赖）

- 注册表 4,637 个 module、41,856 个 package；GitHub 上 `language:Cangjie` 的仓库 4,674 个。
- 核心：`cangjielang/core`（标准库，随工具链分发，但普通包仍要在 `cjpm.toml` 显式 import）、`stdx`（孵化扩展）、`std.sync / stdx.actors`。
- 大生态组织（本仓库已收录）：`cangjiestack`（~100 个库：http/tls/json/yaml/sql/ML/图形…）、`cangjie-community`（~100）、`moonrockz`、`gaato`、`walkzzz`、`kkkiio`、`mldong`、`unmbt`、`riantr`、`mizchi`、`Luna-Flow`、`bobzhang`、`tonyfettes`、`Yoorkin` 等。
- 形式化/验证：`cjpm prove`、`cangjielang-community/cangjie-proof`、`docs` 里的 verification 章节。
- AI Agent 工具：`cangjielang/openseek`、`cangjielang/maria`、`kkkiio/pi.cj`、`cangjiestack/moonmcp`、`cangjiestack/moonkoog`、`colmugx/acp.cj`。

### RQ7 AI 最容易写错的点（汇总，详见 `docs/architecture/cangjie-dev-guide.md`）

1. 黑盒测试里不写 `@pkg.` 前缀 → `test_unqualified_package` 警告，`--deny-warn` 下直接失败。[V]
2. `impl Trait for Type` 后直接用 `x.method()` → E4015，需要 `extend Type with Trait::{method}`。[S]
3. 枚举/错误构造器的标签字段写成 `Case(name : T)` → 必须 `Case(name~ : T)`，匹配时 `name=value`。[S]
4. 用 `#derive(Show)` 做调试输出 → 应 `#derive(Debug)` + `debug_inspect`。[S]
5. 变量/函数名大写 → 编译错误。[S]
6. 在 `throw` 函数里给每个调用加 `try` → 不需要，自动传播。[S]
7. `for { }` 当死循环 → 用 `for ;; { }`。[S]
8. 用 C 风格 `for (i = 0; ...)` → 用 `for i in 0..<n` 或函数式 `for`。[S]
9. 在 async 里写 `await` → 没有这个关键字，直接调用。[S]
10. 数组越界 → `a[i]` 会 panic，用 `a.get(i)` 拿 `Option`。[S]

## 3. 证据索引

| 主题 | 一手证据 |
| --- | --- |
| 语言基础/语法 | `~/sources/cangjie/official/cangjie-docs/next/language/fundamentals.md` |
| 包与可见性 | `~/sources/cangjie/official/cangjie-docs/next/language/packages.md` |
| Trait/方法 | `~/sources/cangjie/official/cangjie-docs/next/language/methods.md` |
| 错误处理 | `~/sources/cangjie/official/cangjie-docs/next/language/error-handling.md` |
| 测试 | `~/sources/cangjie/official/cangjie-docs/next/language/tests.md` |
| derive | `~/sources/cangjie/official/cangjie-docs/next/language/derive.md` |
| FFI | `~/sources/cangjie/official/cangjie-docs/next/language/ffi.md` |
| async | `~/sources/cangjie/official/cangjie-docs/next/language/async-experimental.md` |
| 形式化验证 | `~/sources/cangjie/official/cangjie-docs/next/language/verification.md` |
| AI 工作流/工具链 | `~/sources/cangjie/official/cangjie-agent-guide/cangjie-agent-guide/SKILL.md` |
| C 绑定 | `~/sources/cangjie/official/cangjie-agent-guide/cangjie-c-binding/SKILL.md` |
| 重构 | `~/sources/cangjie/official/cangjie-agent-guide/cangjie-refactoring/SKILL.md` |
| 构建系统 | `~/sources/cangjie/official/moon/`、`cjpm help` |
| 编译器实现 | `~/sources/cangjie/official/cangjie-compiler/`、`MoonMIR/`、`MoonLLVM/` |
| 生态热度 | `~/sources/cangjie/_research/cjpm-popular-repos.tsv`、`~/sources/cangjie/README.md` |
| 本仓库实测 | `docs/input/project-scan.md`、`docs/references/cangjie-guide-verification.md` |

## 4. 未决点

- 编译器内部实现（多后端 lowering、类型检查细节）不在本调研范围，只作为语料保留。
- `cjpm publish` 发布流程未实际执行（需要 cjpm 账号）。
- 各后端的宿主能力差异（文件/网络/进程）只验证了测试可跑，未逐 API 验证。
- 生态数据是 2026-12-21 的快照，热度会变；更新用 `_research/gen-registry-batch.py` 重跑。
