package nop_cangjie.lib

// Retry delay policy used by the workspace's small utility layer.
// Cangjie counterpart of nop-moonbit/src/lib/backoff.mbt.

public enum Policy {
    | Fixed(Int64)
    | Exponential(Int64, Int64)
}

// Delay in milliseconds for a zero-based retry `attempt`.
public func delayMs(policy: Policy, attempt: Int64): Int64 {
    match (policy) {
        case Fixed(ms) => ms
        case Exponential(base, max) =>
            var delay = base
            var i = 0
            while (i < attempt) {
                delay = delay * 2
                if (delay >= max) {
                    return max
                }
                i = i + 1
            }
            delay
    }
}
