package com.salect.salect.domain.policy

import com.salect.salect.domain.model.PriceSignal
import kotlin.test.Test
import kotlin.test.assertEquals

class PriceSignalPolicyTest {
    private fun decide(salePrice: Long, lowest: Long?, rate: Int?): PriceSignal =
        PriceSignalPolicy().decide(
            WishlistSamples.item(1, salePrice = salePrice, lowestRecordedPrice = lowest, realDiscountRate = rate)
        )

    @Test
    fun `기록된 최저가와 견줘 싸고 비싼 것을 가린다`() {
        assertEquals(PriceSignal.LOWER, decide(96_000, lowest = 100_000, rate = 4))
        assertEquals(PriceSignal.HIGHER, decide(106_000, lowest = 100_000, rate = -6))
    }

    @Test
    fun `차이가 1퍼센트가 안 되면 금액으로 가린다`() {
        assertEquals(PriceSignal.LOWEST, decide(99_900, lowest = 100_000, rate = 0))
        assertEquals(PriceSignal.SIMILAR, decide(100_000, lowest = 100_000, rate = 0))
        assertEquals(PriceSignal.SIMILAR, decide(100_100, lowest = 100_000, rate = 0))
    }

    @Test
    fun `기록이 없으면 0퍼센트가 아니라 기록 부족이다`() {
        assertEquals(PriceSignal.INSUFFICIENT, decide(100_000, lowest = null, rate = null))
    }
}
