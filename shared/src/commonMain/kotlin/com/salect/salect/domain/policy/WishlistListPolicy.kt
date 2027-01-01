package com.salect.salect.domain.policy

import com.salect.salect.domain.model.ProductCategory
import com.salect.salect.domain.model.WishlistCategoryCount
import com.salect.salect.domain.model.WishlistItem
import com.salect.salect.domain.model.WishlistSort

/** 위시리스트에서 무엇을 어떤 순서로 보여 줄지 정한다. 서버가 전체 상품을 한 번에 주므로 기기에서 계산한다. */
class WishlistListPolicy {
    private fun comparator(sort: WishlistSort): Comparator<WishlistItem> =
        when (sort) {
            WishlistSort.RECENTLY_ADDED -> compareByDescending { it.addedAt }
            WishlistSort.HIGHEST_DISCOUNT -> compareByDescending<WishlistItem> {
                it.priceComparison.realDiscountRate ?: Int.MIN_VALUE
            }.thenByDescending { it.addedAt }
            WishlistSort.LOWEST_PRICE -> compareBy<WishlistItem> { it.displayPrice }.thenByDescending { it.addedAt }
        }

    /** 상품이 하나라도 있는 분류만 돌려준다. */
    fun countByCategory(items: List<WishlistItem>): List<WishlistCategoryCount> =
        ProductCategory.entries
            .map { category -> WishlistCategoryCount(category, items.count { it.category == category }) }
            .filter { it.count > 0 }

    /** 어떤 순서든 고정 상품을 먼저 보여 준다. [category]가 null이면 모든 분류를 보여 준다. */
    fun arrange(
        items: List<WishlistItem>,
        category: ProductCategory?,
        isPinnedOnly: Boolean,
        sort: WishlistSort
    ): List<WishlistItem> =
        items
            .filter { (category == null || it.category == category) && (!isPinnedOnly || it.isPinned) }
            .sortedWith(compareByDescending<WishlistItem> { it.isPinned }.then(comparator(sort)).thenBy { it.id })
}
