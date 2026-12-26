// mqtt_codec 差分测试子集（对齐 nop-moonbit mqtt_codec/contract.mbt + topic.mbt）
package mqtt_codec

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.ArrayList

func bytesOf(xs: Array<UInt8>): ArrayList<UInt8> {
    let out = ArrayList<UInt8>()
    for (b in xs) { out.add(b) }
    out
}

func arrayFrom(xs: ArrayList<UInt8>): Array<UInt8> {
    let arr = Array<UInt8>(xs.size, repeat: UInt8(0))
    for (i in 0..xs.size) { arr[i] = xs[i] }
    arr
}

@Test
func testVarintRoundTrip() {
    // 单字节 / 两字节 / 三字节 / 四字节边界与越界
    @Assert(varintLen(0) == 1)
    @Assert(varintLen(127) == 1)
    @Assert(varintLen(128) == 2)
    @Assert(varintLen(16383) == 2)
    @Assert(varintLen(16384) == 3)
    @Assert(varintLen(2097151) == 3)
    @Assert(varintLen(2097152) == 4)
    @Assert(varintLen(268435455) == 4)
    let vals = ArrayList<Int64>()
    vals.add(0)
    vals.add(127)
    vals.add(128)
    vals.add(16383)
    vals.add(16384)
    vals.add(2097151)
    vals.add(2097152)
    vals.add(268435455)
    for (v in vals) {
        let out = ArrayList<UInt8>()
        match (encodeVarint(v, out)) {
            case Ok(_) =>
                match (decodeVarint(arrayFrom(out), 0)) {
                    case Ok(r) => @Assert(r.valueV() == v && r.bytesV() == out.size)
                    case Err(e) => @Assert(false)
                }
            case Err(_) => @Assert(false)
        }
    }
    // >4 字节 → BadVarint
    let big = ArrayList<UInt8>()
    @Assert(match (encodeVarint(268435456, big)) { case Err(MqttError.BadVarint) => true case _ => false })
}

@Test
func testPingreqRoundTrip() {
    match (encodeFrame(MqttFrame.FPingReq)) {
        case Ok(buf) =>
            @Assert(buf.size == 2)
            @Assert(buf[0] == 0xC0 && buf[1] == 0)
            match (decodeFrame(buf)) {
                case Ok(MqttFrame.FPingReq) => @Assert(true)
                case _ => @Assert(false)
            }
        case Err(e) => @Assert(false)
    }
}

@Test
func testConnectRoundTrip() {
    let f = MqttFrame.FConnect(ConnectFrame("client-1", 60))
    match (encodeFrame(f)) {
        case Ok(buf) =>
            match (decodeFrame(buf)) {
                case Ok(MqttFrame.FConnect(g)) =>
                    @Assert(g == ConnectFrame("client-1", 60))
                case Ok(_) => @Assert(false)
                case Err(e) => @Assert(false)
            }
        case Err(e) => @Assert(false)
    }
}

@Test
func testPublishQos0Qos1RoundTrip() {
    // QoS0：packet_id 恒为 0
    let payload = Array<UInt8>(3, repeat: UInt8(0))
    payload[0] = 1
    payload[1] = 2
    payload[2] = 3
    let p0 = MqttFrame.FPublish(PublishFrame(0, "a/b", 0, payload))
    match (encodeFrame(p0)) {
        case Ok(buf) =>
            match (decodeFrame(buf)) {
                case Ok(MqttFrame.FPublish(g)) =>
                    @Assert(g.qosV() == 0 && g.topicV() == "a/b" && g.packetIdV() == 0)
                    @Assert(g == PublishFrame(0, "a/b", 0, payload))
                case _ => @Assert(false)
            }
        case Err(e) => @Assert(false)
    }
    // QoS1：packet_id 必须非零
    let p1 = MqttFrame.FPublish(PublishFrame(1, "a/b", 42, payload))
    match (encodeFrame(p1)) {
        case Ok(buf) =>
            match (decodeFrame(buf)) {
                case Ok(MqttFrame.FPublish(g)) =>
                    @Assert(g.qosV() == 1 && g.packetIdV() == 42)
                case _ => @Assert(false)
            }
        case Err(_) => @Assert(false)
    }
    // QoS1 packet_id=0 → ProtocolViolation
    let bad = MqttFrame.FPublish(PublishFrame(1, "a/b", 0, payload))
    match (encodeFrame(bad)) {
        case Ok(buf) =>
            @Assert(match (decodeFrame(buf)) {
                case Err(ProtocolViolation(_)) => true
                case _ => false
            })
        case Err(_) => @Assert(false)
    }
    // QoS2 编码侧拒绝
    let p2 = MqttFrame.FPublish(PublishFrame(2, "a/b", 7, payload))
    @Assert(match (encodeFrame(p2)) {
        case Err(ProtocolViolation(_)) => true
        case _ => false
    })
}

@Test
func testSubscribeDecodeRejected() {
    // SUBSCRIBE/SUBACK 解码到类型码即报 ProtocolViolation（差异登记）
    // 构造 type=8（SUBSCRIBE）帧：0x82 0x02 0x00 0x01
    let buf = Array<UInt8>(4, repeat: UInt8(0))
    buf[0] = 0x82
    buf[1] = 0x02
    buf[2] = 0x00
    buf[3] = 0x01
    @Assert(match (decodeFrame(buf)) {
        case Err(UnknownType(8)) => true
        case _ => false
    })
}

@Test
func testTruncatedFrames() {
    // 空 buffer
    let empty = Array<UInt8>(0, repeat: UInt8(0))
    @Assert(match (decodeFrame(empty)) { case Err(Truncated) => true case _ => false })
    // 剩余长度声称 10 但只有 2 字节
    let buf = Array<UInt8>(2, repeat: UInt8(0))
    buf[0] = 0xC0
    buf[1] = 10
    @Assert(match (decodeFrame(buf)) { case Err(Truncated) => true case _ => false })
}

@Test
func testTopicValidationAndMatching() {
    // SUBSCRIBE 过滤器
    @Assert(match (validateSubscribeTopic("a/+/c")) { case Ok(_) => true case _ => false })
    @Assert(match (validateSubscribeTopic("a/#")) { case Ok(_) => true case _ => false })
    @Assert(match (validateSubscribeTopic("#")) { case Ok(_) => true case _ => false })
    @Assert(match (validateSubscribeTopic("a/#/c")) { case Err(BadTopic(_)) => true case _ => false })
    @Assert(match (validateSubscribeTopic("a/x+/c")) { case Err(BadTopic(_)) => true case _ => false })
    // PUBLISH 主题禁通配
    @Assert(match (validatePublishTopic("a/b/c")) { case Ok(_) => true case _ => false })
    @Assert(match (validatePublishTopic("a/+/c")) { case Err(BadTopic(_)) => true case _ => false })
    @Assert(match (validatePublishTopic("a/#")) { case Err(BadTopic(_)) => true case _ => false })
    // 通配匹配
    @Assert(topicMatches("a/+/c", "a/b/c"))
    @Assert(!topicMatches("a/+/c", "a/b/d"))
    @Assert(topicMatches("a/#", "a/b/c/d"))
    @Assert(topicMatches("#", "a/b"))
    @Assert(!topicMatches("a/b", "a/b/c"))
    @Assert(topicMatches("a/b", "a/b"))
    // ACL
    let pats = ArrayList<String>()
    pats.add("tenant1/+/telemetry")
    pats.add("tenant2/#")
    @Assert(aclSubscribe(pats, "tenant1/d1/telemetry"))
    @Assert(aclSubscribe(pats, "tenant2/x/y"))
    @Assert(!aclSubscribe(pats, "tenant3/d1/telemetry"))
}

@Test
func testConnAckAndPubAckRoundTrip() {
    let ca = MqttFrame.FConnAck(ConnAckFrame(true, 0))
    match (encodeFrame(ca)) {
        case Ok(buf) =>
            match (decodeFrame(buf)) {
                case Ok(MqttFrame.FConnAck(g)) => @Assert(g == ConnAckFrame(true, 0))
                case _ => @Assert(false)
            }
        case Err(_) => @Assert(false)
    }
    let pa = MqttFrame.FPubAck(PubAckFrame(99))
    match (encodeFrame(pa)) {
        case Ok(buf) =>
            match (decodeFrame(buf)) {
                case Ok(MqttFrame.FPubAck(g)) => @Assert(g == PubAckFrame(99))
                case _ => @Assert(false)
            }
        case Err(_) => @Assert(false)
    }
}
