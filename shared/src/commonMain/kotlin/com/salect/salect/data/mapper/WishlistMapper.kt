package com.salect.salect.data.mapper

import com.salect.salect.data.remote.PriceComparisonDto
import com.salect.salect.data.remote.WishlistItemDto
import com.salect.salect.domain.model.PriceComparison
import com.salect.salect.domain.model.PriceReliability
import com.salect.salect.domain.model.ProductCategory
import com.salect.salect.domain.model.WishlistItem
import kotlin.time.Instant

/** 앱이 모르는 값이 와도 목록 전체가 실패하지 않도록 기록 부족으로 본다. */
internal fun PriceComparisonDto.toDomain(): PriceComparison =
    PriceComparison(
        reliability = PriceReliability.entries.find { it.name == reliability } ?: PriceReliability.INSUFFICIENT,
        lowestRecordedPrice = lowestPrice,
        lowestRecordedOn = lowestRecordedOn,
        realDiscountRate = discountRate
    )

internal fun WishlistItemDto.toDomain(): WishlistItem =
    WishlistItem(
        id = id,
        name = name,
        category = ProductCategory.entries.find { it.name == category } ?: ProductCategory.ETC,
        salePrice = salePrice,
        couponPrice = couponPrice,
        isPinned = isMustBuy,
        addedAt = Instant.parse(addedAt),
        priceComparison = priceComparison.toDomain()
    )
