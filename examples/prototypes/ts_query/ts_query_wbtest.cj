// ts_query 差分测试子集（对齐 nop-moonbit ts_query/contract.mbt + bucket.mbt）
package ts_query

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList

func row(d: String, m: String, ts: Int64, v: Float64): TelemetryRow {
    TelemetryRow(d, m, ts, v)
}

func rowsList(rows: Array<TelemetryRow>): ArrayList<TelemetryRow> {
    let xs = ArrayList<TelemetryRow>()
    for (r in rows) { xs.add(r) }
    xs
}

@Test
func testWindowStartAndBucketIndex() {
    // 10s 窗口对齐
    @Assert(windowStart(1234567890, 10000) == 1234560000)
    @Assert(windowStart(0, 10000) == 0)
    @Assert(windowStart(9999, 10000) == 0)
    @Assert(windowStart(10000, 10000) == 10000)
    // 非法窗口 → None
    @Assert(match (bucketIndex(100, 0)) { case None => true case _ => false })
    @Assert(match (bucketIndex(100, -5)) { case None => true case _ => false })
    @Assert(match (bucketIndex(25000, 10000)) { case Some(i) => i == 2 case _ => false })
}

@Test
func testDownsampleAggregates() {
    let rows = rowsList([
        row("d1", "temp", 1000, 1.0),
        row("d1", "temp", 11000, 3.0),
        row("d1", "temp", 15000, 5.0),
        row("d2", "temp", 12000, 2.5),
    ])
    let aggs = downsample(rows, 10000)
    @Assert(aggs.size == 3)
    // 桶 0：n=1 sum=1
    @Assert(aggs[0].describe() == "d1/temp@0 n=1 sum=1 max=1 min=1")
    // 桶 10000：d1 n=2 sum=8 max=5 min=3
    @Assert(aggs[1].describe() == "d1/temp@10000 n=2 sum=8 max=5 min=3")
    // 桶 10000：d2 n=1
    @Assert(aggs[2].describe() == "d2/temp@10000 n=1 sum=2.5 max=2.5 min=2.5")
}

@Test
func testDownsampleTimeRangeFilter() {
    let rows = rowsList([
        row("d1", "temp", 500, 1.0),
        row("d1", "temp", 11000, 3.0),
    ])
    let aggs = downsample(rows, 10000, fromMs: 1000, toMs: 20000)
    @Assert(aggs.size == 1) // ts=500 被过滤
    @Assert(aggs[0].bucket == 10000)
}

@Test
func testQueryLatestBatch() {
    let rows = rowsList([
        row("d1", "temp", 1000, 1.0),
        row("d1", "temp", 9000, 2.0),
        row("d1", "press", 9000, 7.0),
        row("d2", "temp", 5000, 4.0),
    ])
    let ids = ArrayList<String>()
    ids.add("d1")
    ids.add("d2")
    ids.add("ghost")
    let latest = queryLatestBatch(rows, ids)
    @Assert(latest.size == 3) // d1@9000 两条 + d2@5000 一条；ghost 无数据跳过
    for (r in latest) {
        @Assert(r.tsValue() >= 5000)
    }
}

@Test
func testBoundedWriteQueueBackpressure() {
    match (BoundedWriteQueue.create(2)) {
        case Ok(q) =>
            @Assert(q.offer(row("d", "m", 1, 1.0)))
            @Assert(q.offer(row("d", "m", 2, 2.0)))
            @Assert(!q.offer(row("d", "m", 3, 3.0))) // 满 → 丢弃
            @Assert(q.droppedCount() == 1)
            let drained = q.drain()
            @Assert(drained.size == 2)
            @Assert(q.droppedCount() == 1) // drain 不清零计数
            @Assert(q.offer(row("d", "m", 4, 4.0))) // drain 后可再写
        case Err(_) => @Assert(false)
    }
    // 非法容量 → Err
    @Assert(match (BoundedWriteQueue.create(0)) { case Err(_) => true case _ => false })
}

@Test
func testBucketPushdownDialect() {
    @Assert(bucketPushdown(Dialect.Postgres))
    @Assert(bucketPushdown(Dialect.Tdengine))
    let desc = aggregateDesc("ts_metric", "value", "value", 60000, 1000, 2000)
    @Assert(desc.sql.contains("GROUP BY"))
    @Assert(desc.values.size == 3)
    let td = bucketPushdownTdengine("ts_metric_stable", "value", "device_id", 60000, 1000, 2000)
    @Assert(td.sql.contains("INTERVAL(60000a)"))
    let pg = latestPushdownPg("ts_metric", idsOf(["d1", "d2"]), "ts")
    @Assert(pg.sql.contains("DISTINCT ON"))
    @Assert(pg.values.size == 2)
    let filter = tdengineFilterDesc("ts_metric_stable", "device_id", "value", 1000, 2000)
    @Assert(filter.sql.contains("ts >= $1"))
}

func idsOf(names: Array<String>): ArrayList<String> {
    let xs = ArrayList<String>()
    for (n in names) { xs.add(n) }
    xs
}

@Test
func testEventToRow() {
    let r = eventToRow(TelemetryEvent("d9", "temp", 42, 3.14), tenant: "t1")
    @Assert(r.deviceIdValue() == "d9")
    @Assert(r.tsValue() == 42)
}
