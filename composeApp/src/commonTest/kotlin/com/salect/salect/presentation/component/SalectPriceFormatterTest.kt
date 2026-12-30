package com.salect.salect.presentation.component

import kotlin.test.Test
import kotlin.test.assertEquals

class SalectPriceFormatterTest {
    @Test
    fun `가격은 천 단위로 끊어 표시한다`() {
        assertEquals("1,259,000원", SalectPriceFormatter.price(1_259_000))
        assertEquals("900원", SalectPriceFormatter.price(900))
        assertEquals("30%", SalectPriceFormatter.discountRate(30))
    }
}
