package com.salect.salect.data.remote

import kotlinx.serialization.Serializable

/** 서버 응답 중 목록 화면이 쓰는 부분. */
@Serializable
internal data class WishlistItemDto(
    val id: Long,
    val name: String,
    val category: String,
    val salePrice: Long,
    val couponPrice: Long? = null,
    val isMustBuy: Boolean,
    val addedAt: String,
    val priceComparison: PriceComparisonDto
)
