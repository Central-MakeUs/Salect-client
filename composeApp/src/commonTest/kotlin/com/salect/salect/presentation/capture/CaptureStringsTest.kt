package com.salect.salect.presentation.capture

import kotlin.test.Test
import kotlin.test.assertEquals

class CaptureStringsTest {
    @Test
    fun `걸린 시간은 소수 둘째 자리까지 표시한다`() {
        assertEquals("상품 3개 · 1.05초", CaptureStrings.summary(count = 3, seconds = 1.049))
        assertEquals("상품 0개 · 0.00초", CaptureStrings.summary(count = 0, seconds = 0.0))
    }
}
