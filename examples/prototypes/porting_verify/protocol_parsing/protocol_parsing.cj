// porting_verify/protocol_parsing：CRC16/Modbus、三级校验、TelemetryEvent 投影
package protocol_parsing

import std.collection.ArrayList

public enum Res<T, E> {
    | Ok(T)
    | Err(E)
}

public enum ProtocolError {
    | PBadCrc
    | PBadAddress
    | PBadFunction
    | PTruncated
    public func describe(): String {
        match (this) {
            case PBadCrc => "BadCrc"
            case PBadAddress => "BadAddress"
            case PBadFunction => "BadFunction"
            case PTruncated => "Truncated"
        }
    }
}

// CRC16/Modbus（多项式 0xA001，初值 0xFFFF）
public func crc16Modbus(data: Array<UInt8>): Int64 {
    var crc: Int64 = 0xFFFF
    for (b in data) {
        crc = crc ^ Int64(b)
        for (_i in 0..8) {
            if ((crc & 1) != 0) {
                crc = (crc >> 1) ^ 0xA001
            } else {
                crc = crc >> 1
            }
        }
    }
    crc
}

public struct TelemetryEvent {
    let address: Int64
    let value: Float64
    public init(address: Int64, value: Float64) {
        this.address = address
        this.value = value
    }
    public func addressV(): Int64 { address }
    public func valueV(): Float64 { value }
}

// 请求构造：addr(1) + func(1) + reg(2) + count(2) + crc(2)（低字节在前）
public func buildRequest(address: Int64, startReg: Int64, count: Int64): Array<UInt8> {
    let body = ArrayList<UInt8>()
    body.add(UInt8(address))
    body.add(UInt8(3)) // 读保持寄存器
    body.add(UInt8((startReg >> 8) & 0xFF))
    body.add(UInt8(startReg & 0xFF))
    body.add(UInt8((count >> 8) & 0xFF))
    body.add(UInt8(count & 0xFF))
    let arr = Array<UInt8>(body.size, repeat: UInt8(0))
    for (i in 0..body.size) { arr[i] = body[i] }
    let crc = crc16Modbus(arr)
    let out = ArrayList<UInt8>()
    for (b in body) { out.add(b) }
    out.add(UInt8(crc & 0xFF))
    out.add(UInt8((crc >> 8) & 0xFF))
    let res = Array<UInt8>(out.size, repeat: UInt8(0))
    for (i in 0..out.size) { res[i] = out[i] }
    res
}

// 响应解析：addr + func + byteCount + data + crc；三级校验（长度→crc→addr/func）
public func parseResponse(buf: Array<UInt8>): Res<ArrayList<TelemetryEvent>, ProtocolError> {
    // ① 长度
    if (buf.size < 5) {
        return Err<ArrayList<TelemetryEvent>, ProtocolError>(ProtocolError.PTruncated)
    }
    // ② CRC（最后两字节，低前）
    let dataEnd = buf.size - 2
    let data = Array<UInt8>(dataEnd, repeat: UInt8(0))
    for (i in 0..dataEnd) { data[i] = buf[i] }
    let want = crc16Modbus(data)
    let gotLo = Int64(buf[buf.size - 2])
    let gotHi = Int64(buf[buf.size - 1])
    let got = gotLo | (gotHi << 8)
    if (got != want) {
        return Err<ArrayList<TelemetryEvent>, ProtocolError>(ProtocolError.PBadCrc)
    }
    // ③ 地址与功能码
    let addr = Int64(data[0])
    let fn = Int64(data[1])
    if (addr < 1 || addr > 247) {
        return Err<ArrayList<TelemetryEvent>, ProtocolError>(ProtocolError.PBadAddress)
    }
    if (fn != 3) {
        return Err<ArrayList<TelemetryEvent>, ProtocolError>(ProtocolError.PBadFunction)
    }
    let n = Int64(data[2]) / 2
    let out = ArrayList<TelemetryEvent>()
    for (i in 0..n) {
        let hi = Int64(data[3 + i * 2])
        let lo = Int64(data[4 + i * 2])
        let raw = hi * 256 + lo
        // 值域投影：寄存器原始值 → 0.1 精度浮点
        out.add(TelemetryEvent(addr, Float64(raw) / 10.0))
    }
    Ok<ArrayList<TelemetryEvent>, ProtocolError>(out)
}
