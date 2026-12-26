/// docmeta fixtures — negative sample (diagnostics demo)。
/// Cangjie 语法移植（对齐 nop-moonbit doc_meta/fixtures/negative_sample.mbt）。
/// 本文件有意产生结构化诊断：
/// EUnknownTag（自造 @tag）、EOrphanDoc、ESignatureMismatch、
/// EBadAttr（对非 pub 成员 reflect）。
/// This doc block floats: the first non-comment token after the blank
/// line is not a declaration head, so it is an orphan doc.

orphan_marker + 1

/// Hidden state must not be reflected (pub-only violation)。
// @custom.reflect(granularity="props")
struct HiddenState {
    let secret: String
}

/// Uses a self-made narrative tag and a mismatched @param name。
///
/// @mood happy
/// @param wrongname 不存在于签名中的参数名
public func report(level: Int64): Int64 {
    level
}
