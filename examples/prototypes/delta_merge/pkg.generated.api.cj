// Generated interface listing（对齐 nop-moonbit 的 pkg.generated.mbti）
package delta_merge

// 对齐来源：nop-moonbit examples/prototypes/delta_merge/pkg.generated.mbti
//
// public enum FieldType { FStr | FAmount | FBool | FDate | FTimestamp | FInt | FLong }
// public enum FieldDefault { NoDefault | DefInt(Int64) | DefBool(Bool) }
// public struct FieldDef — fieldTypeName() / isUpdatable() / Equatable
// public struct ActionDef — targetName() / Equatable
// public class ModelTable — entityName / fieldNames / actionNames / getField / getAction / putField / putAction
// public class DeltaLayer — priorityValue()
// public enum WriteError { ReadOnlyField | UnknownWriteField }
// public enum MergeError { UnknownField | UnknownAction | ControlledWrite }
// public struct MergeReport { table; conflicts }
// public func voucherBaseTable(): ModelTable
// public func voucherDeltaLayer(): DeltaLayer
// public func thinOverrideLayer(): DeltaLayer
// public func bizGenActions(): ArrayList<String>
// public func makeLayer(Int64, extendsSuper!, fields!, actions!): DeltaLayer
// public func checkWrite(ModelTable, String): Res<Unit, WriteError>
// public func mergeDelta(ModelTable, ArrayList<DeltaLayer>): Res<ModelTable, MergeError>
// public func mergeWithReport(ModelTable, ArrayList<DeltaLayer>): Res<MergeReport, MergeError>
// public func tableFieldEq(ModelTable, ModelTable): Bool
