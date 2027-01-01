package com.salect.salect.domain.policy

import com.salect.salect.domain.model.PriceComparison
import com.salect.salect.domain.model.PriceReliability
import com.salect.salect.domain.model.ProductCategory
import com.salect.salect.domain.model.WishlistItem
import kotlin.time.Instant

internal object WishlistSamples {
    fun item(
        id: Long,
        category: ProductCategory = ProductCategory.TOP,
        salePrice: Long = 10_000,
        couponPrice: Long? = null,
        isPinned: Boolean = false,
        lowestRecordedPrice: Long? = null,
        realDiscountRate: Int? = null
    ) = WishlistItem(
        id = id,
        name = "상품 $id",
        category = category,
        salePrice = salePrice,
        couponPrice = couponPrice,
        isPinned = isPinned,
        // id가 클수록 나중에 담았다.
        addedAt = Instant.fromEpochSeconds(id),
        priceComparison = PriceComparison(
            reliability = if (realDiscountRate == null) PriceReliability.INSUFFICIENT else PriceReliability.SUFFICIENT,
            lowestRecordedPrice = lowestRecordedPrice,
            lowestRecordedOn = null,
            realDiscountRate = realDiscountRate
        )
    )
}
