package nop_cangjie.lib

import std.unittest.*
import std.unittest.testmacro.*

@Test
func test_fixed_policy_ignores_attempt() {
    @Assert(delayMs(Fixed(100), 5) == 100)
}

@Test
func test_exponential_policy_doubles_and_caps() {
    @Assert(delayMs(Exponential(100, 350), 0) == 100)
    @Assert(delayMs(Exponential(100, 350), 1) == 200)
    @Assert(delayMs(Exponential(100, 350), 2) == 350)
    @Assert(delayMs(Exponential(100, 350), 99) == 350)
}
