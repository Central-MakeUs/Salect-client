package com.salect.salect.domain.policy

import com.salect.salect.domain.model.CaptureArea
import com.salect.salect.domain.model.RereadLine
import kotlin.test.Test
import kotlin.test.assertEquals

class RereadLinePolicyTest {
    private val policy = RereadLinePolicy()

    @Test
    fun `절반을 넘게 똑같이 읽힌 글자를 쓴다`() {
        assertEquals(
            RereadLine("HM00509KT1016 5", isShortened = false),
            policy.decide(listOf("HM00509KT1016 5", "HMO0509KT1016 5", "HM00509KT1016 5"))
        )
    }

    @Test
    fun `끝의 점 개수가 달라도 같은 글자로 본다`() {
        assertEquals(RereadLine("WW60308EK6281", isShortened = true), policy.decide(listOf("WW60308EK6281.", "WW60308EK6281…")))
    }

    @Test
    fun `한 번만 읽히거나 서로 다르면 글자를 쓰지 않는다`() {
        assertEquals(RereadLine(null, isShortened = false), policy.decide(listOf("HM00509KT1016 5")))
        assertEquals(RereadLine(null, isShortened = false), policy.decide(listOf("HMOO509KT1016", "HMO0509KT1016")))
        assertEquals(RereadLine(null, isShortened = false), policy.decide(emptyList()))
    }

    @Test
    fun `한글을 기호로 잘못 읽은 글자는 쓰지 않는다`() {
        assertEquals(RereadLine(null, isShortened = true), policy.decide(listOf("* MR98682UE88...", "* MR98682UE88...")))
    }

    @Test
    fun `숫자 0과 알파벳 O를 헷갈린 글자는 똑같이 읽혀도 쓰지 않는다`() {
        assertEquals(RereadLine(null, isShortened = false), policy.decide(listOf("HMOO509KT1016 5", "HMOO509KT1016 5")))
    }

    @Test
    fun `줄 끝만 볼 때는 오른쪽 60퍼센트를 본다`() {
        assertEquals(CaptureArea(200, 10, 500, 50), policy.tailOf(CaptureArea(0, 10, 500, 50)))
    }
}
