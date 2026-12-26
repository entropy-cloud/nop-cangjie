# doc_meta 原型（WI40）：注释元数据提取器端到端样例（Cangjie 移植）

对齐 `~/app/nop-moonbit/examples/prototypes/doc_meta`。Cangjie 侧的提取器实现体
由 `src/doc_meta`/`src/doc_ast`/`src/doc_lexer` + `cmd/main` 承载（本目录仅 fixtures）。

## fixtures 说明

| 文件 | 内容 |
| --- | --- |
| `fixtures/sample_core.cj` | 声明全集（struct/enum/exception/interface/func/let/const）+ 陷阱：`////` 普通注释、字符串内 `//`、嵌套块注释、`@custom.*` 注释行穿越 |
| `fixtures/sample_service.cj` | `#custom.feature` 正例、`#custom.reflect` props+access:read 正例、固定叙述标签全集（@param/@returns/@throws/@deprecated） |
| `fixtures/negative_sample.cj` | 负例：孤儿 doc 块、pub-only 违例 reflect、自造叙事标签、@param 名与签名不匹配 |

## 用法（对齐 MoonBit 侧命令面）

```sh
source ~/sources/cangjie/sdk/cangjie/envsetup.sh
cjpm run --name nop_cangjie_cli   # doc-extract 子命令（cmd/main）
```

开关：`--strict`（lenient→fatal）、`--out <dir>`（写产物）、`--module <name>`。

## 输出面

- stdout：`feature-inventory:`（按 path/decl/id 稳定排序）+ `diagnostics:`（`file:line:col: kind: message`）。
- 产物：`<out>/<module>.docmeta.delta.reflect.yaml` — `#custom.reflect` 物化生成物，带「GENERATED — DO NOT EDIT」头。
