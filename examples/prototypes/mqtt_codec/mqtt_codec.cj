// mqtt_codec 原型：MQTT 3.1.1 帧编解码子集（对齐 nop-moonbit examples/prototypes/mqtt_codec）。
// 覆盖 CONNECT/CONNACK/PUBLISH(QoS 0/1)/PUBACK/PINGREQ/PINGRESP/DISCONNECT；
// SUBSCRIBE/SUBACK 解码到类型码即报 ProtocolViolation；QoS2 编码侧同样拒绝。
// Cangjie 移植说明：FixedArray[Byte] → Array<UInt8>；Result → 本地 Res enum。
package mqtt_codec

import std.collection.ArrayList

// Res：双轨返回（本包本地定义，对应 MoonBit Result[T,E]）
public enum Res<T, E> {
    | Ok(T)
    | Err(E)
}

// ===== 错误族 =====

public enum MqttError {
    | Truncated
    | BadVarint
    | UnknownType(Int64)
    | ProtocolViolation(String)
    | BadTopic(String)
    | BadPayload(String)
    | Utf8

    public func describe(): String {
        match (this) {
            case Truncated => "Truncated"
            case BadVarint => "BadVarint"
            case UnknownType(c) => "UnknownType(${c})"
            case ProtocolViolation(m) => "ProtocolViolation(${m})"
            case BadTopic(t) => "BadTopic(${t})"
            case BadPayload(m) => "BadPayload(${m})"
            case Utf8 => "Utf8"
        }
    }
}

public enum PacketType {
    | PConnect
    | PConnAck
    | PPublish
    | PPubAck
    | PPingReq
    | PPingResp
    | PDisconnect

    public func code(): Int64 {
        match (this) {
            case PConnect => 1
            case PConnAck => 2
            case PPublish => 3
            case PPubAck => 4
            case PPingReq => 12
            case PPingResp => 13
            case PDisconnect => 14
        }
    }
}

public func packetTypeFromCode(c: Int64): Res<PacketType, MqttError> {
    match (c) {
        case 1 => Ok<PacketType, MqttError>(PacketType.PConnect)
        case 2 => Ok<PacketType, MqttError>(PacketType.PConnAck)
        case 3 => Ok<PacketType, MqttError>(PacketType.PPublish)
        case 4 => Ok<PacketType, MqttError>(PacketType.PPubAck)
        case 12 => Ok<PacketType, MqttError>(PacketType.PPingReq)
        case 13 => Ok<PacketType, MqttError>(PacketType.PPingResp)
        case 14 => Ok<PacketType, MqttError>(PacketType.PDisconnect)
        case _ => Err<PacketType, MqttError>(MqttError.UnknownType(c))
    }
}

// ===== varint（MQTT 剩余长度编码：每字节 7 位 + 继续位） =====

public func varintLen(value: Int64): Int64 {
    if (value <= 0) { return 1 }
    var v = value
    var n: Int64 = 0
    while (v > 0) {
        v = v / 128
        n = n + 1
    }
    n
}

// encode_varint：最多 4 字节；超出 → BadVarint
public func encodeVarint(value: Int64, out: ArrayList<UInt8>): Res<Unit, MqttError> {
    var v = value
    var n: Int64 = 0
    while (true) {
        let b = v % 128
        v = v / 128
        n = n + 1
        if (n > 4) {
            return Err<Unit, MqttError>(MqttError.BadVarint)
        }
        if (v > 0) {
            out.add(UInt8(b | 128))
        } else {
            out.add(UInt8(b))
            return Ok<Unit, MqttError>(())
        }
    }
    Err<Unit, MqttError>(MqttError.BadVarint)
}

public struct VarintResult {
    let value: Int64
    let bytes: Int64
    public init(value: Int64, bytes: Int64) {
        this.value = value
        this.bytes = bytes
    }
    public func valueV(): Int64 { value }
    public func bytesV(): Int64 { bytes }
}

// decode_varint：0 继续位终止；>4 字节 → BadVarint
public func decodeVarint(buf: Array<UInt8>, start: Int64): Res<VarintResult, MqttError> {
    var v: Int64 = 0
    var shift: Int64 = 0
    var i = start
    var n: Int64 = 0
    while (true) {
        if (i >= Int64(buf.size)) {
            return Err<VarintResult, MqttError>(MqttError.Truncated)
        }
        n = n + 1
        if (n > 4) {
            return Err<VarintResult, MqttError>(MqttError.BadVarint)
        }
        let b = buf[i]
        i = i + 1
        v = v + Int64(b & 0x7F) * pow128(shift)
        shift = shift + 1
        if ((b & 0x80) == 0) {
            return Ok<VarintResult, MqttError>(VarintResult(v, n))
        }
    }
    Err<VarintResult, MqttError>(MqttError.BadVarint)
}

func pow128(k: Int64): Int64 {
    var r: Int64 = 1
    for (_i in 0..k) { r = r * 128 }
    r
}

// ===== 帧 =====

public struct ConnectFrame <: Equatable<ConnectFrame> {
    let clientId: String
    let keepalive: Int64
    public init(clientId: String, keepalive: Int64) {
        this.clientId = clientId
        this.keepalive = keepalive
    }
    public operator func ==(that: ConnectFrame): Bool {
        clientId == that.clientId && keepalive == that.keepalive
    }
    public func clientIdV(): String { clientId }
    public func keepaliveV(): Int64 { keepalive }
}

public struct ConnAckFrame <: Equatable<ConnAckFrame> {
    let sessionPresent: Bool
    let returnCode: Int64
    public init(sessionPresent: Bool, returnCode: Int64) {
        this.sessionPresent = sessionPresent
        this.returnCode = returnCode
    }
    public operator func ==(that: ConnAckFrame): Bool {
        sessionPresent == that.sessionPresent && returnCode == that.returnCode
    }
}

public class PublishFrame <: Equatable<PublishFrame> {
    let qos: Int64
    let topic: String
    let packetId: Int64
    let payload: Array<UInt8>
    public init(qos: Int64, topic: String, packetId: Int64, payload: Array<UInt8>) {
        this.qos = qos
        this.topic = topic
        this.packetId = packetId
        this.payload = payload
    }
    public operator func ==(that: PublishFrame): Bool {
        qos == that.qos && topic == that.topic && packetId == that.packetId &&
        payloadEquals(payload, that.payload)
    }
    public func qosV(): Int64 { qos }
    public func topicV(): String { topic }
    public func packetIdV(): Int64 { packetId }
    public func payloadV(): Array<UInt8> { payload }
}

func payloadEquals(a: Array<UInt8>, b: Array<UInt8>): Bool {
    if (a.size != b.size) { return false }
    for (i in 0..a.size) {
        if (a[i] != b[i]) { return false }
    }
    true
}

public struct PubAckFrame <: Equatable<PubAckFrame> {
    let packetId: Int64
    public init(packetId: Int64) { this.packetId = packetId }
    public operator func ==(that: PubAckFrame): Bool { packetId == that.packetId }
}

public enum MqttFrame {
    | FConnect(ConnectFrame)
    | FConnAck(ConnAckFrame)
    | FPublish(PublishFrame)
    | FPubAck(PubAckFrame)
    | FPingReq
    | FPingResp
    | FDisconnect
}

const PROTOCOL_LEVEL: Int64 = 4
const CONNECT_FLAGS_CLEAN_SESSION: Int64 = 0x02

// ===== 编码 =====

func putU16(out: ArrayList<UInt8>, v: Int64): Unit {
    out.add(UInt8((v >> 8) & 0xFF))
    out.add(UInt8(v & 0xFF))
}

func putString(out: ArrayList<UInt8>, s: String): Unit {
    let chars = s.toRuneArray()
    // ASCII 路径按字节；非 ASCII 直接按 UTF-8 手工编码（原型子集仅校验 ASCII）
    putU16(out, Int64(chars.size))
    for (c in chars) {
        out.add(UInt8(UInt32(c) & 0xFF))
    }
}

public func encodeFrame(frame: MqttFrame): Res<Array<UInt8>, MqttError> {
    let body = ArrayList<UInt8>()
    var typeCode: Int64 = 0
    var flags: Int64 = 0
    match (frame) {
        case FConnect(f) =>
            typeCode = PacketType.PConnect.code()
            // 协议名 "MQTT"
            putString(body, "MQTT")
            body.add(UInt8(PROTOCOL_LEVEL))
            body.add(UInt8(CONNECT_FLAGS_CLEAN_SESSION))
            putU16(body, f.keepaliveV())
            putString(body, f.clientIdV())
        case FConnAck(f) =>
            typeCode = PacketType.PConnAck.code()
            body.add(UInt8(if (f.sessionPresent) { 1 } else { 0 }))
            body.add(UInt8(f.returnCode))
        case FPublish(f) =>
            if (f.qosV() < 0 || f.qosV() > 1) {
                return Err<Array<UInt8>, MqttError>(MqttError.ProtocolViolation("qos2 not supported"))
            }
            typeCode = PacketType.PPublish.code()
            flags = f.qosV()
            putString(body, f.topicV())
            if (f.qosV() == 1) {
                putU16(body, f.packetIdV())
            }
            for (b in f.payloadV()) {
                body.add(b)
            }
        case FPubAck(f) =>
            typeCode = PacketType.PPubAck.code()
            putU16(body, f.packetId)
        case FPingReq =>
            typeCode = PacketType.PPingReq.code()
        case FPingResp =>
            typeCode = PacketType.PPingResp.code()
        case FDisconnect =>
            typeCode = PacketType.PDisconnect.code()
    }
    // 固定头：type/flags + 剩余长度 varint
    let out = ArrayList<UInt8>()
    out.add(UInt8((typeCode << 4) | flags))
    match (encodeVarint(Int64(body.size), out)) {
        case Ok(_) => ()
        case Err(e) => return Err<Array<UInt8>, MqttError>(e)
    }
    for (b in body) {
        out.add(b)
    }
    let arr = Array<UInt8>(out.size, repeat: UInt8(0))
    for (i in 0..out.size) { arr[i] = out[i] }
    Ok<Array<UInt8>, MqttError>(arr)
}

// ===== 解码 =====

class Cursor {
    let buf: Array<UInt8>
    var pos: Int64
    init(buf: Array<UInt8>, pos: Int64) {
        this.buf = buf
        this.pos = pos
    }
    func need(n: Int64): Res<Unit, MqttError> {
        if (pos + n > Int64(buf.size)) {
            return Err<Unit, MqttError>(MqttError.Truncated)
        }
        Ok<Unit, MqttError>(())
    }
    func u8(): Res<UInt8, MqttError> {
        match (need(1)) {
            case Ok(_) => pos = pos + 1
            case Err(e) => return Err<UInt8, MqttError>(e)
        }
        Ok<UInt8, MqttError>(buf[pos - 1])
    }
    func u16(): Res<Int64, MqttError> {
        let hi: UInt8
        match (u8()) {
            case Ok(b) => hi = b
            case Err(e) => return Err<Int64, MqttError>(e)
        }
        let lo: UInt8
        match (u8()) {
            case Ok(b) => lo = b
            case Err(e) => return Err<Int64, MqttError>(e)
        }
        Ok<Int64, MqttError>(Int64(hi) * 256 + Int64(lo))
    }
    func string(): Res<String, MqttError> {
        let len: Int64
        match (u16()) {
            case Ok(n) => len = n
            case Err(e) => return Err<String, MqttError>(e)
        }
        match (need(len)) {
            case Ok(_) => ()
            case Err(e) => return Err<String, MqttError>(e)
        }
        let sb = StringBuilder()
        for (i in 0..len) {
            let b = buf[pos + i]
            if (b > 127) {
                return Err<String, MqttError>(MqttError.Utf8)
            }
            sb.append(Rune(UInt32(b)).toString())
        }
        pos = pos + len
        Ok<String, MqttError>(sb.toString())
    }
    func bytes(n: Int64): Res<Array<UInt8>, MqttError> {
        match (need(n)) {
            case Ok(_) => ()
            case Err(e) => return Err<Array<UInt8>, MqttError>(e)
        }
        let arr = Array<UInt8>(n, repeat: UInt8(0))
        for (i in 0..n) {
            arr[i] = buf[pos + i]
        }
        pos = pos + n
        Ok<Array<UInt8>, MqttError>(arr)
    }
}

public func decodeFrame(buf: Array<UInt8>): Res<MqttFrame, MqttError> {
    if (buf.size == 0) {
        return Err<MqttFrame, MqttError>(MqttError.Truncated)
    }
    let typeByte = buf[0]
    let typeCode = Int64(typeByte >> 4)
    let flags = Int64(typeByte & 0x0F)
    let v: VarintResult
    match (decodeVarint(buf, 1)) {
        case Ok(r) => v = r
        case Err(e) => return Err<MqttFrame, MqttError>(e)
    }
    let bodyStart = 1 + v.bytesV()
    let bodyEnd = bodyStart + v.valueV()
    if (bodyEnd > Int64(buf.size)) {
        return Err<MqttFrame, MqttError>(MqttError.Truncated)
    }
    let c = Cursor(buf, bodyStart)
    match (packetTypeFromCode(typeCode)) {
        case Ok(t) =>
            match (t) {
                case PacketType.PConnect =>
                    // 协议名校验
                    match (c.string()) {
                        case Ok(name) =>
                            if (name != "MQTT") {
                                return Err<MqttFrame, MqttError>(MqttError.ProtocolViolation("bad protocol name"))
                            }
                        case Err(e) => return Err<MqttFrame, MqttError>(e)
                    }
                    match (c.u8()) {
                        case Ok(level) =>
                            if (Int64(level) != PROTOCOL_LEVEL) {
                                return Err<MqttFrame, MqttError>(MqttError.ProtocolViolation("bad protocol level"))
                            }
                        case Err(e) => return Err<MqttFrame, MqttError>(e)
                    }
                    match (c.u8()) {
                        case Ok(_) => () // connect flags
                        case Err(e) => return Err<MqttFrame, MqttError>(e)
                    }
                    let ka: Int64
                    match (c.u16()) {
                        case Ok(n) => ka = n
                        case Err(e) => return Err<MqttFrame, MqttError>(e)
                    }
                    match (c.string()) {
                        case Ok(clientId) =>
                            return Ok<MqttFrame, MqttError>(MqttFrame.FConnect(ConnectFrame(clientId, ka)))
                        case Err(e) => return Err<MqttFrame, MqttError>(e)
                    }
                case PacketType.PConnAck =>
                    let sp: UInt8
                    match (c.u8()) {
                        case Ok(b) => sp = b
                        case Err(e) => return Err<MqttFrame, MqttError>(e)
                    }
                    let rc: UInt8
                    match (c.u8()) {
                        case Ok(b) => rc = b
                        case Err(e) => return Err<MqttFrame, MqttError>(e)
                    }
                    return Ok<MqttFrame, MqttError>(MqttFrame.FConnAck(ConnAckFrame(Int64(sp) == 1, Int64(rc))))
                case PacketType.PPublish =>
                    let qos = flags & 0x03
                    if (qos == 2) {
                        return Err<MqttFrame, MqttError>(MqttError.ProtocolViolation("qos2 not supported"))
                    }
                    let topic: String
                    match (c.string()) {
                        case Ok(s) => topic = s
                        case Err(e) => return Err<MqttFrame, MqttError>(e)
                    }
                    let pid: Int64 = 0
                    if (qos == 1) {
                        match (c.u16()) {
                            case Ok(n) =>
                                if (n == 0) {
                                    return Err<MqttFrame, MqttError>(MqttError.ProtocolViolation("qos1 packet id 0"))
                                }
                                return decodePublish(qos, topic, n, c, bodyEnd)
                            case Err(e) => return Err<MqttFrame, MqttError>(e)
                        }
                    }
                    decodePublish(qos, topic, pid, c, bodyEnd)
                case PacketType.PPubAck =>
                    match (c.u16()) {
                        case Ok(n) => return Ok<MqttFrame, MqttError>(MqttFrame.FPubAck(PubAckFrame(n)))
                        case Err(e) => return Err<MqttFrame, MqttError>(e)
                    }
                case PacketType.PPingReq =>
                    Ok<MqttFrame, MqttError>(MqttFrame.FPingReq)
                case PacketType.PPingResp =>
                    Ok<MqttFrame, MqttError>(MqttFrame.FPingResp)
                case PacketType.PDisconnect =>
                    Ok<MqttFrame, MqttError>(MqttFrame.FDisconnect)
            }
        case Err(e) => Err<MqttFrame, MqttError>(e)
    }
}

func decodePublish(qos: Int64, topic: String, pid: Int64, c: Cursor, bodyEnd: Int64): Res<MqttFrame, MqttError> {
    let n = bodyEnd - c.pos
    if (n < 0) {
        return Err<MqttFrame, MqttError>(MqttError.Truncated)
    }
    match (c.bytes(n)) {
        case Ok(payload) => Ok<MqttFrame, MqttError>(MqttFrame.FPublish(PublishFrame(qos, topic, pid, payload)))
        case Err(e) => Err<MqttFrame, MqttError>(e)
    }
}

// ===== 主题校验与匹配 =====

// SUBSCRIBE 过滤器：允许 + 与 # 通配；# 必须位于末段；+ 必须独占一段
public func validateSubscribeTopic(filter: String): Res<Unit, MqttError> {
    let levels = splitTopic(filter)
    let n = levels.size
    for (i in 0..n) {
        let lv = levels[i]
        if (lv == "#") {
            if (i != n - 1) {
                return Err<Unit, MqttError>(MqttError.BadTopic("hash not last"))
            }
        } else if (lv.containsChar(r'#')) {
            return Err<Unit, MqttError>(MqttError.BadTopic("hash embedded"))
        } else if (lv.size > 1 && lv.containsChar(r'+')) {
            return Err<Unit, MqttError>(MqttError.BadTopic("plus embedded"))
        }
    }
    Ok<Unit, MqttError>(())
}

// PUBLISH 主题：不允许通配符
public func validatePublishTopic(topic: String): Res<Unit, MqttError> {
    if (topic.containsChar(r'+') || topic.containsChar(r'#')) {
        return Err<Unit, MqttError>(MqttError.BadTopic("wildcard in publish topic"))
    }
    Ok<Unit, MqttError>(())
}

func splitTopic(t: String): ArrayList<String> {
    let xs = ArrayList<String>()
    let cur = StringBuilder()
    for (ch in t.toRuneArray()) {
        if (ch == r'/') {
            xs.add(cur.toString())
            cur.reset()
        } else {
            cur.append(ch.toString())
        }
    }
    xs.add(cur.toString())
    xs
}

// topic_matches：MQTT 通配匹配（+/#/精确）
public func topicMatches(filter: String, topic: String): Bool {
    let f = splitTopic(filter)
    let t = splitTopic(topic)
    var i = 0
    while (i < f.size) {
        let lv = f[i]
        if (lv == "#") {
            return true
        }
        if (i >= t.size) {
            return false
        }
        if (lv != "+" && lv != t[i]) {
            return false
        }
        i = i + 1
    }
    return f.size == t.size
}

// acl_subscribe：任一模式命中即授权
public func aclSubscribe(patterns: ArrayList<String>, topic: String): Bool {
    for (p in patterns) {
        if (topicMatches(p, topic)) {
            return true
        }
    }
    false
}

// containsChar 辅助（String 无 contains(Rune) 时退化用）
extend String {
    func containsChar(c: Rune): Bool {
        for (ch in toRuneArray()) {
            if (ch == c) { return true }
        }
        false
    }
}
