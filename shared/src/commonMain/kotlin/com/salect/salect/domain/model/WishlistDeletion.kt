package com.salect.salect.domain.model

/** 상품을 지울 때 저장한 조합이 어떻게 바뀌는지. [affectedItems]가 비어 있으면 확인 없이 지워도 된다. */
data class WishlistDeletion(
    val itemIds: List<Long>,
    /** 조합이 사라지는 상품이 먼저 온다. */
    val affectedItems: List<WishlistDeletionItem>,
    /** 남는 상품이 없어 함께 사라지는 조합의 수 */
    val removedCombinationCount: Int,
    /** 상품이 빠진 채로 남는 조합이 있는지 */
    val hasRemainingCombination: Boolean
)
