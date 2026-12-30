package com.salect.salect.domain.model

import kotlin.time.Instant

data class WishlistItem(
    val id: Long,
    val name: String,
    val category: ProductCategory,
    val salePrice: Long,
    val isPinned: Boolean,
    val addedAt: Instant,
    val priceComparison: PriceComparison
)
