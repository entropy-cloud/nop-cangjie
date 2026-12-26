// Generated interface listing（对齐 nop-moonbit 的 pkg.generated.mbti）
package eql_subset

// 对齐来源：nop-moonbit examples/prototypes/eql_subset/pkg.generated.mbti
//
// public enum Dialect { DPostgres | DMySQL }
// public enum TokKind { TIdent | TStr | TInt | TOp | TComma | TLParen | TRParen | TDot | TStar }
// public struct Tok { kind; text; pos }
// public struct ParseError { pos; msg } — describe()
// public enum CmpOp { CmpEq..CmpGe }
// public enum Expr { EColumn | EField | ELitV | EStrLit | EIntLit }
// public enum Cond { Compare | And | Or | In | IsNull | IsNotNull | Like }
// public struct Select { entity; fields; where }
// public struct ParseOutcome { ast; errors } — hasErrors()
// public func lex(String, ArrayList<ParseError>): ArrayList<Tok>
// public func parse(String): ParseOutcome
// public struct SqlDesc { sql; values } — sqlText() / paramValues()
// public func genSql(Select, Dialect): SqlDesc
// public class Driver — inTx / query()
// public func withTx(Driver, () -> Unit): Unit
// public enum Res<T,E> { Ok | Err }
