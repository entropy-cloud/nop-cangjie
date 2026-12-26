// Generated interface listing（对齐 nop-moonbit 的 pkg.generated.mbti）
package ts_query

// 对齐来源：nop-moonbit examples/prototypes/ts_query/pkg.generated.mbti
//
// public struct SqlDesc { sql; values }
// public enum SqlValue { SInt | SFloat | SStr | SNull }
// public enum Dialect { Postgres | Tdengine }
// public struct TelemetryEvent { deviceId; metricName; ts; value }
// public class TelemetryRow { deviceId; metricName; ts; var value }
// public class AggRow { deviceId; metricName; bucket; windowStart; windowEnd; var count; var sum; var max; var min }
// public class BoundedWriteQueue — create / offer / drain / droppedCount
// public func windowStart(ts, intervalMs, alignMs!): Int64
// public func bucketIndex(ts, intervalMs, alignMs!): Option<Int64>
// public func downsample(rows, intervalMs, fromMs!, toMs!): ArrayList<AggRow>
// public func queryLatestBatch(rows, deviceIds): ArrayList<TelemetryRow>
// public func eventToRow(TelemetryEvent, tenant!): TelemetryRow
// public func bucketPushdown(Dialect): Bool
// public func aggregateDesc(...): SqlDesc
// public func bucketPushdownTdengine(...): SqlDesc
// public func latestPushdownPg(...): SqlDesc
// public func tdengineFilterDesc(...): SqlDesc
// public enum Res<T,E> { Ok | Err }
