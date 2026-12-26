// ts_query 原型：时序查询下推（对齐 nop-moonbit examples/prototypes/ts_query）。
// 分桶聚合、latest 批量查询、有界写队列、方言（Postgres/TDengine）SQL 下推描述。
// Cangjie 移植说明：SqlDesc 的 values 用 SqlValue 枚举承载（Int64/Float64/String/Null）。
package ts_query

import std.collection.ArrayList
import std.collection.HashMap

public enum SqlValue {
    | SInt(Int64)
    | SFloat(Float64)
    | SStr(String)
    | SNull
}

public struct SqlDesc {
    let sql: String
    let values: ArrayList<SqlValue>
    public init(sql: String, values: ArrayList<SqlValue>) {
        this.sql = sql
        this.values = values
    }
}

public enum Dialect {
    | Postgres
    | Tdengine
}

public struct TelemetryEvent {
    let deviceId: String
    let metricName: String
    let ts: Int64
    let value: Float64
    public init(deviceId: String, metricName: String, ts: Int64, value: Float64) {
        this.deviceId = deviceId
        this.metricName = metricName
        this.ts = ts
        this.value = value
    }
}

public class TelemetryRow {
    let deviceId: String
    let metricName: String
    let ts: Int64
    public var value: Float64
    public init(deviceId: String, metricName: String, ts: Int64, value: Float64) {
        this.deviceId = deviceId
        this.metricName = metricName
        this.ts = ts
        this.value = value
    }
    public func deviceIdValue(): String { deviceId }
    public func metricNameValue(): String { metricName }
    public func tsValue(): Int64 { ts }
}

public class AggRow {
    let deviceId: String
    let metricName: String
    let bucket: Int64
    let windowStart: Int64
    let windowEnd: Int64
    public var count: Int64
    public var sum: Float64
    public var max: Float64
    public var min: Float64
    public init(deviceId: String, metricName: String, bucket: Int64, windowStart: Int64, windowEnd: Int64) {
        this.deviceId = deviceId
        this.metricName = metricName
        this.bucket = bucket
        this.windowStart = windowStart
        this.windowEnd = windowEnd
        this.count = 0
        this.sum = 0.0
        this.max = -Float64.Inf
        this.min = Float64.Inf
    }
    static func f(v: Float64): String {
        if (v == Float64(Int64(v))) { return "${Int64(v)}" }
        // 2.500000 → 2.5：去掉小数尾部 0
        let chars = "${v}".toRuneArray()
        var end = chars.size
        while (end > 0 && chars[end - 1] == r'0') { end = end - 1 }
        if (end > 0 && chars[end - 1] == r'.') { end = end - 1 }
        let sb = StringBuilder()
        for (i in 0..end) { sb.append(chars[i].toString()) }
        sb.toString()
    }
    public func describe(): String {
        "${deviceId}/${metricName}@${bucket} n=${count} sum=${f(sum)} max=${f(max)} min=${f(min)}"
    }
    public func deviceIdValue(): String { deviceId }
    public func metricNameValue(): String { metricName }
}

// ===== 分桶 =====

// window_start：给定时间戳与窗口宽度，返回窗口起点（floor 对齐）
public func windowStart(ts: Int64, intervalMs: Int64, alignMs!: Int64 = 0): Int64 {
    let rel = ts - alignMs
    alignMs + (rel / intervalMs) * intervalMs
}

// bucket_index：时间戳所在桶序号；负值/非法窗口 → None
public func bucketIndex(ts: Int64, intervalMs: Int64, alignMs!: Int64 = 0): Option<Int64> {
    if (intervalMs <= 0) { return None<Int64> }
    Some((ts - alignMs) / intervalMs)
}

// downsample：行集按 (device, metric, bucket) 聚合
public func downsample(rows: ArrayList<TelemetryRow>, intervalMs: Int64,
                       fromMs!: Int64 = 0, toMs!: Int64 = 9223372036854775807): ArrayList<AggRow> {
    let out = ArrayList<AggRow>()
    let index = HashMap<String, AggRow>()
    for (r in rows) {
        if (r.tsValue() < fromMs || r.tsValue() >= toMs) { continue }
        let bucket = windowStart(r.tsValue(), intervalMs)
        let key = "${r.deviceIdValue()}|${r.metricNameValue()}|${bucket}"
        let agg: AggRow
        match (index.get(key)) {
            case Some(a) => agg = a
            case None =>
                agg = AggRow(r.deviceIdValue(), r.metricNameValue(), bucket,
                    bucket, bucket + intervalMs)
                index.add(key, agg)
                out.add(agg)
        }
        agg.count = agg.count + 1
        agg.sum = agg.sum + r.value
        if (r.value > agg.max) { agg.max = r.value }
        if (r.value < agg.min) { agg.min = r.value }
    }
    // 稳定输出：按 (device, metric, bucket) 排序
    let sorted = ArrayList<AggRow>()
    for (a in out) { sorted.add(a) }
    insertionSortAgg(sorted)
    sorted
}

func insertionSortAgg(xs: ArrayList<AggRow>): Unit {
    for (i in 1..xs.size) {
        let key = xs[i]
        var j = i - 1
        while (j >= 0 && aggKey(xs[j]) > aggKey(key)) {
            xs[j + 1] = xs[j]
            j = j - 1
        }
        xs[j + 1] = key
    }
}

func aggKey(a: AggRow): String {
    "${a.deviceIdValue()}|${a.metricNameValue()}|${a.bucket}"
}

// latest_pushdown：每设备取最新一批（批量窗口查询：ts >= max_ts - lag）
public func queryLatestBatch(rows: ArrayList<TelemetryRow>, deviceIds: ArrayList<String>): ArrayList<TelemetryRow> {
    let out = ArrayList<TelemetryRow>()
    for (d in deviceIds) {
        var maxTs: Int64 = -1
        for (r in rows) {
            if (r.deviceIdValue() == d && r.tsValue() > maxTs) { maxTs = r.tsValue() }
        }
        if (maxTs < 0) { continue }
        for (r in rows) {
            if (r.deviceIdValue() == d && r.tsValue() == maxTs) { out.add(r) }
        }
    }
    out
}

public func eventToRow(e: TelemetryEvent, tenant!: String = "default"): TelemetryRow {
    // tenant 仅参与路由注记（原型不建模存储列）
    let _ = tenant
    TelemetryRow(e.deviceId, e.metricName, e.ts, e.value)
}

// ===== 有界写队列（背压：满则丢弃并计数） =====

public class BoundedWriteQueue {
    let capacity: Int64
    public var dropped: Int64
    let buf: ArrayList<TelemetryRow>

    public init(capacity: Int64) {
        this.capacity = capacity
        this.dropped = 0
        this.buf = ArrayList<TelemetryRow>()
    }

    public static func create(capacity: Int64): Res<BoundedWriteQueue, String> {
        if (capacity <= 0) {
            return Err<BoundedWriteQueue, String>("capacity must be positive")
        }
        Ok<BoundedWriteQueue, String>(BoundedWriteQueue(capacity))
    }

    public func offer(r: TelemetryRow): Bool {
        if (buf.size >= capacity) {
            dropped = dropped + 1
            return false
        }
        buf.add(r)
        true
    }

    public func drain(): ArrayList<TelemetryRow> {
        let out = ArrayList<TelemetryRow>()
        for (r in buf) { out.add(r) }
        buf.clear()
        out
    }

    public func droppedCount(): Int64 { dropped }
}

// Res：双轨返回（本包本地定义，对应 MoonBit Result[T,E]）
public enum Res<T, E> {
    | Ok(T)
    | Err(E)
}

// ===== 方言下推 =====

// bucket_pushdown：分桶聚合是否可整体下推到方言端（原型判定面）
public func bucketPushdown(d: Dialect): Bool {
    match (d) {
        case Postgres => true // date_bin / generate_series 支持
        case Tdengine => true // INTERVAL(window) 原生支持
    }
}

// aggregate_desc：Postgres 方言分桶聚合 SQL 描述
public func aggregateDesc(table: String, deviceIdCol: String, valueCol: String,
                          intervalMs: Int64, fromMs: Int64, toMs: Int64): SqlDesc {
    let values = ArrayList<SqlValue>()
    values.add(SInt(fromMs))
    values.add(SInt(toMs))
    values.add(SInt(intervalMs))
    SqlDesc(
        "SELECT device_id, metric_name, FLOOR((ts - $1) / $3) * $3 + $1 AS bucket, COUNT(*), SUM(${valueCol}), MAX(${valueCol}), MIN(${valueCol}) FROM ${table} WHERE ts >= $1 AND ts < $2 GROUP BY 1, 2, 3 ORDER BY 1, 2, 3",
        values)
}

// bucket_pushdown_tdengine：TDengine 方言（INTERVAL 窗口）
public func bucketPushdownTdengine(stable: String, valueCol: String, tagCol: String,
                                   intervalMs: Int64, fromMs: Int64, toMs: Int64): SqlDesc {
    let values = ArrayList<SqlValue>()
    values.add(SInt(fromMs))
    values.add(SInt(toMs))
    SqlDesc(
        "SELECT _wstart, LAST(${valueCol}) FROM ${stable} WHERE ts >= $1 AND ts < $2 INTERVAL(${intervalMs}a) GROUP BY ${tagCol}",
        values)
}

// latest_pushdown_pg：每设备最新值批量查询（DISTINCT ON 投影）
public func latestPushdownPg(table: String, deviceIds: ArrayList<String>, tsCol: String): SqlDesc {
    let values = ArrayList<SqlValue>()
    var i = 1
    var inList = StringBuilder()
    for (d in deviceIds) {
        if (i > 1) { inList.append(",") }
        inList.append("$${i}")
        values.add(SStr(d))
        i = i + 1
    }
    SqlDesc(
        "SELECT DISTINCT ON (device_id) device_id, metric_name, ${tsCol}, value FROM ${table} WHERE device_id IN (${inList.toString()}) ORDER BY device_id, ${tsCol} DESC",
        values)
}

// tdengine_filter_desc：TDengine 超级表过滤查询描述
public func tdengineFilterDesc(stable: String, tagCol: String, valueCol: String,
                               fromMs: Int64, toMs: Int64): SqlDesc {
    let values = ArrayList<SqlValue>()
    values.add(SInt(fromMs))
    values.add(SInt(toMs))
    SqlDesc(
        "SELECT ts, ${valueCol} FROM ${stable} WHERE ${tagCol} IS NOT NULL AND ts >= $1 AND ts < $2",
        values)
}
