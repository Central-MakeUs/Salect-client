package com.salect.salect.domain.policy

import com.salect.salect.domain.model.PriceReliability
import com.salect.salect.domain.model.PriceSignal
import com.salect.salect.domain.model.WishlistItem

class PriceSignalPolicy {
    /** 반올림한 할인율이 0이면 원래 금액을 견줘 더 싼지 가린다. */
    fun decide(item: WishlistItem): PriceSignal {
        val lowestPrice = item.priceComparison.lowestRecordedPrice
        val discountRate = item.priceComparison.realDiscountRate

        return when {
            item.priceComparison.reliability == PriceReliability.INSUFFICIENT -> PriceSignal.INSUFFICIENT
            lowestPrice == null || discountRate == null -> PriceSignal.INSUFFICIENT
            discountRate > 0 -> PriceSignal.LOWER
            discountRate < 0 -> PriceSignal.HIGHER
            item.salePrice < lowestPrice -> PriceSignal.LOWEST
            else -> PriceSignal.SIMILAR
        }
    }
}
