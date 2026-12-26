/// docmeta fixtures — service declarations (feature + reflect positives)。
/// Cangjie 语法移植（对齐 nop-moonbit doc_meta/fixtures/sample_service.mbt）。
/// Service configuration.
///
/// @returns 配置对象
// @custom.reflect(granularity="props", access="read")
public struct ServiceConfig {
    let name: String
    let port: Int64
}

/// Dispatch an event.
///
/// @param topic 主题名
/// @param payload 事件负载
/// @returns 是否投递成功
/// @throws EDispatchFailed 投递失败时抛出
/// @deprecated 使用 dispatch_v2 替代
// @custom.feature(id="svc-dispatch", owner="svc", since="2026Q2")
public func dispatch(topic: String, payloadSize: Int64): Bool {
    topic != ""
}

/// Reflect on a whole-type surface (full granularity, no access key).
// (full-granularity reflect demo removed: first-delta slot uniqueness — see doc_meta unit tests)
public struct ServiceMeta {
    let version: Int64
}
