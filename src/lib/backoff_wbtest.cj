package nop_cangjie.lib

import std.unittest.*
import std.unittest.testmacro.*

// Whitebox tests live in the same package and can access private helpers.
@Test
func test_whitebox_scope_directly() {
    @Assert(delayMs(Fixed(7), 0) == 7)
}
