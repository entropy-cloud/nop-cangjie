// Generated interface listing（对齐 nop-moonbit 的 pkg.generated.mbti）
package value_and_errors

// 由 cjc/cjpm 产出的公开 API 清单（人工同步；实际以源码为准）。
// 对齐来源：nop-moonbit examples/prototypes/value_and_errors/pkg.generated.mbti
//
// package value_and_errors
//
// public struct Dec { unscaled: Int64; scale: Int64 }
// public func decParse(String): Option<Dec>
// public func decToString(Dec): String
// public func decCompare(Dec, Dec): Int64
// public func decAdd(Dec, Dec): Dec
// public func decSub(Dec, Dec): Dec
// public func decMul(Dec, Dec): Dec
// public func decDiv(Dec, Dec, scale!: Int64): Dec
// public func decDivHalfEven(Dec, Dec, scale!: Int64): Dec
// public enum Value { VNull | VBool(Bool) | VInt(Int64) | VDec(Dec) | VStr(String) | VList | VMap }
// public enum NumKind { KInt | KDec }
// public func numKind(Value): Option<NumKind>
// public func promote(Value, Value): Option<NumKind>
// public func toDec(Value): Option<Dec>
// public func valueAdd(Value, Value): Option<Value>
// public func valueCompare(Value, Value): Option<Int64>
// public func valueEq(Value, Value): Bool
// public func toJson(Value): String
// public func parseJsonText(String): Value
// public func jsonRoundTrip(String): String
// public struct ErrCtx { loc: String; seq: Int64 }
// public class NopException <: Exception
// public struct FailureBean { errorCode; errorMsg; params }
// public enum ErrorKind { KDao | KEql | KOther }
// public func classify(NopException): ErrorKind
// public func failureBean(NopException): FailureBean
// public func checkToOneProp(loc!, seq!, entityName!, propName!): Unit
// public func parseInterval(loc!, seq!, raw!): Unit
// public enum Res<T,E> { Ok(T) | Err(E) }
// public func resolvePropAsResult(entityName!, propName!): Res<String, FailureBean>
