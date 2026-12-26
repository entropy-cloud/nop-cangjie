package protocol_parsing

import std.unittest.*
import std.unittest.testmacro.*

@Test
func testCrc16KnownVector() {
    // CRC16/Modbus 经典向量："123456789" → 0x4B37
    let msg = Array<UInt8>(9, repeat: UInt8(0))
    let s = "123456789"
    for (i in 0..9) { msg[i] = UInt8(s.toArray()[i]) }
    @Assert(crc16Modbus(msg) == 0x4B37)
}

@Test
func testRequestResponseRoundTrip() {
    let req = buildRequest(1, 0, 2)
    // 模拟响应：addr=1 func=3 count=4 bytes data(2 regs=0x0064, 0x0019) + crc
    let body = Array<UInt8>(7, repeat: UInt8(0))
    body[0] = 1
    body[1] = 3
    body[2] = 4
    body[3] = 0
    body[4] = 100 // 0x0064 → 10.0
    body[5] = 0
    body[6] = 25  // 0x0019 → 2.5
    let crc = crc16Modbus(body)
    let resp = Array<UInt8>(9, repeat: UInt8(0))
    for (i in 0..7) { resp[i] = body[i] }
    resp[7] = UInt8(crc & 0xFF)
    resp[8] = UInt8((crc >> 8) & 0xFF)
    match (parseResponse(resp)) {
        case Ok(events) =>
            @Assert(events.size == 2)
            @Assert(events[0].addressV() == 1)
            @Assert(events[0].valueV() == 10.0)
            @Assert(events[1].valueV() == 2.5)
        case Err(e) => @Assert(false)
    }
}

@Test
func testThreeLevelValidation() {
    // ① 截断
    let short = Array<UInt8>(3, repeat: UInt8(0))
    @Assert(match (parseResponse(short)) { case Err(PTruncated) => true case _ => false })
    // ② CRC 错
    let body = Array<UInt8>(5, repeat: UInt8(0))
    body[0] = 1
    body[1] = 3
    body[2] = 2
    body[3] = 0
    body[4] = 10
    let resp = Array<UInt8>(7, repeat: UInt8(0))
    for (i in 0..5) { resp[i] = body[i] }
    resp[5] = 0
    resp[6] = 0
    @Assert(match (parseResponse(resp)) { case Err(PBadCrc) => true case _ => false })
    // ③ 地址越界（CRC 正确）
    body[0] = 250
    let crc2 = crc16Modbus(body)
    let resp2 = Array<UInt8>(7, repeat: UInt8(0))
    for (i in 0..5) { resp2[i] = body[i] }
    resp2[5] = UInt8(crc2 & 0xFF)
    resp2[6] = UInt8((crc2 >> 8) & 0xFF)
    @Assert(match (parseResponse(resp2)) { case Err(PBadAddress) => true case _ => false })
    // ③ 功能码错
    body[0] = 1
    body[1] = 8
    let crc3 = crc16Modbus(body)
    let resp3 = Array<UInt8>(7, repeat: UInt8(0))
    for (i in 0..5) { resp3[i] = body[i] }
    resp3[5] = UInt8(crc3 & 0xFF)
    resp3[6] = UInt8((crc3 >> 8) & 0xFF)
    @Assert(match (parseResponse(resp3)) { case Err(PBadFunction) => true case _ => false })
}
