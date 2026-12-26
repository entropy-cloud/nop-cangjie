// Generated interface listing（对齐 nop-moonbit 的 pkg.generated.mbti）
package enum_vm

// 对齐来源：nop-moonbit examples/prototypes/enum_vm/pkg.generated.mbti
//
// public enum Expr { ENum | EStr | EBool | ENull | EUndefLit | EVar | EUn | EBin | ELog
//   | ECoalesce | ETernary | EMember | ECall }
// public enum Value { VNull | VUndef | VBool | VNum | VStr | VList | VObj }
// public enum EvalError { EUndefinedVar | EUnpopulatedAccess | EBadCallTarget | EBadOperand }
// public class EvalException <: Exception — error(): EvalError
// public class Env — fromArray / put / get
// public func eval(Expr, Env): Value（throw EvalException）
// public func compile(Expr): ArrayList<Instr>
// public func exec(ArrayList<Instr>, Env): Value（throw EvalException）
// public enum Instr { PushConst | LoadVar | OpAdd..OpGte | OpNot | OpNeg | OpPos | Dup | Pop
//   | Jump | JumpIfFalse | JumpIfTrue | JumpIfNotNullish | LoadMember | LoadMemberSafe | Call | Halt }
// public enum PairOutcome { POk(Value, Value) | PErr(EvalError, EvalError) }
// public func runPair(Expr, Env): PairOutcome
// public func errEq(EvalError, EvalError): Bool
