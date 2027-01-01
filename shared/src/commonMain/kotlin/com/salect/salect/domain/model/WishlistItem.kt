package com.salect.salect.domain.model

import kotlin.time.Instant

data class WishlistItem(
    val id: Long,
    val name: String,
    val category: ProductCategory,
    val salePrice: Long,
    /** 상품 쿠폰을 쓴 가격. 쿠폰이 없으면 null이다. */
    val couponPrice: Long?,
    val isPinned: Boolean,
    val addedAt: Instant,
    val priceComparison: PriceComparison
) {
    /** 화면에 보여 주는 가격. 상품 쿠폰이 있으면 쿠폰을 쓴 가격이다. */
    val displayPrice: Long
        get() = couponPrice ?: salePrice
}
