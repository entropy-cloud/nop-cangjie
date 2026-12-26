// Generated interface listing（对齐 nop-moonbit 的 pkg.generated.mbti）
package mqtt_codec

// 对齐来源：nop-moonbit examples/prototypes/mqtt_codec/pkg.generated.mbti
//
// public enum MqttError { Truncated | BadVarint | UnknownType(Int64) | ProtocolViolation
//   | BadTopic | BadPayload | Utf8 }
// public enum PacketType { PConnect..PDisconnect } — code()
// public func packetTypeFromCode(Int64): Res<PacketType, MqttError>
// public func varintLen(Int64): Int64
// public func encodeVarint(Int64, ArrayList<UInt8>): Res<Unit, MqttError>
// public func decodeVarint(Array<UInt8>, Int64): Res<VarintResult, MqttError>
// public struct ConnectFrame { clientId; keepalive }
// public struct ConnAckFrame { sessionPresent; returnCode }
// public class PublishFrame { qos; topic; packetId; payload }
// public struct PubAckFrame { packetId }
// public enum MqttFrame { FConnect | FConnAck | FPublish | FPubAck | FPingReq | FPingResp | FDisconnect }
// public func encodeFrame(MqttFrame): Res<Array<UInt8>, MqttError>
// public func decodeFrame(Array<UInt8>): Res<MqttFrame, MqttError>
// public func validateSubscribeTopic(String): Res<Unit, MqttError>
// public func validatePublishTopic(String): Res<Unit, MqttError>
// public func topicMatches(filter, topic): Bool
// public func aclSubscribe(patterns, topic): Bool
// public enum Res<T,E> { Ok | Err }
