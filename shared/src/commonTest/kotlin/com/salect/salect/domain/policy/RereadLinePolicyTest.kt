package com.salect.salect.domain.policy

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class RereadLinePolicyTest {
    private val policy = RereadLinePolicy()

    @Test
    fun `절반을 넘게 똑같이 읽힌 글자를 쓴다`() {
        assertEquals(
            "HM00509KT1016 5",
            policy.decide(listOf("HM00509KT1016 5", "HMO0509KT1016 5", "HM00509KT1016 5"))
        )
    }

    @Test
    fun `끝의 점 개수가 달라도 같은 글자로 본다`() {
        assertEquals("WW60308EK6281...", policy.decide(listOf("WW60308EK6281.", "WW60308EK6281…")))
    }

    @Test
    fun `한 번만 읽히거나 서로 다르면 글자를 쓰지 않는다`() {
        assertNull(policy.decide(listOf("HM00509KT1016 5")))
        assertNull(policy.decide(listOf("HMOO509KT1016", "HMO0509KT1016")))
        assertNull(policy.decide(emptyList()))
    }

    @Test
    fun `한글을 기호로 잘못 읽은 글자는 쓰지 않는다`() {
        assertNull(policy.decide(listOf("* MR98682UE88...", "* MR98682UE88...")))
    }

    @Test
    fun `알파벳 O와 숫자 0이 섞여도 바꾸지 않고 읽은 그대로 쓴다`() {
        assertEquals("12OZ 캔버스", policy.decide(listOf("12OZ 캔버스", "12OZ 캔버스")))
        assertEquals("HMOO509KT1016 5", policy.decide(listOf("HMOO509KT1016 5", "HMOO509KT1016 5")))
    }
}
