package com.salect.salect.domain.policy

import com.salect.salect.domain.model.ProductCategory
import com.salect.salect.domain.model.WishlistCategoryCount
import com.salect.salect.domain.model.WishlistItem
import com.salect.salect.domain.model.WishlistSort
import kotlin.test.Test
import kotlin.test.assertEquals

class WishlistListPolicyTest {
    private val policy = WishlistListPolicy()

    private val items = listOf(
        WishlistSamples.item(1, ProductCategory.BAG, salePrice = 30_000, lowestRecordedPrice = 30_300, realDiscountRate = 1),
        WishlistSamples.item(2, ProductCategory.TOP, salePrice = 20_000, isPinned = true),
        WishlistSamples.item(3, ProductCategory.TOP, salePrice = 10_000),
        WishlistSamples.item(4, ProductCategory.OUTER, salePrice = 10_000, lowestRecordedPrice = 12_500, realDiscountRate = 20)
    )

    private fun ids(
        category: ProductCategory? = null,
        isPinnedOnly: Boolean = false,
        sort: WishlistSort = WishlistSort.RECENTLY_ADDED,
        source: List<WishlistItem> = items
    ): List<Long> = policy.arrange(source, category, isPinnedOnly, sort).map { it.id }

    @Test
    fun `상품이 있는 분류만 정해진 순서로 센다`() {
        assertEquals(
            listOf(
                WishlistCategoryCount(ProductCategory.OUTER, 1),
                WishlistCategoryCount(ProductCategory.TOP, 2),
                WishlistCategoryCount(ProductCategory.BAG, 1)
            ),
            policy.countByCategory(items)
        )
        assertEquals(emptyList(), policy.countByCategory(emptyList()))
    }

    @Test
    fun `고정 상품을 먼저 두고 고른 순서로 보여 준다`() {
        assertEquals(listOf(2L, 4L, 3L, 1L), ids())
        assertEquals(listOf(2L, 4L, 1L, 3L), ids(sort = WishlistSort.HIGHEST_DISCOUNT))
        assertEquals(listOf(2L, 4L, 3L, 1L), ids(sort = WishlistSort.LOWEST_PRICE))
    }

    @Test
    fun `분류와 고정 여부로 거른다`() {
        assertEquals(listOf(2L, 3L), ids(category = ProductCategory.TOP))
        assertEquals(listOf(2L), ids(isPinnedOnly = true))
        assertEquals(emptyList(), ids(category = ProductCategory.BAG, isPinnedOnly = true))
        assertEquals(emptyList(), ids(source = emptyList()))
    }

    @Test
    fun `쿠폰을 쓴 가격으로 낮은 가격 순을 정한다`() {
        val source = listOf(
            WishlistSamples.item(1, salePrice = 20_000, couponPrice = 9_000),
            WishlistSamples.item(2, salePrice = 10_000)
        )

        assertEquals(listOf(1L, 2L), ids(sort = WishlistSort.LOWEST_PRICE, source = source))
    }
}
