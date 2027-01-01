package com.salect.salect.domain.model

/** 지우면 저장한 조합에서도 빠지는 상품. */
data class WishlistDeletionItem(
    val item: WishlistItem,
    /** 상품이 든 조합 중 대표. 함께 사라지는 조합이 있으면 그 조합이다. */
    val combinationKind: CombinationKind,
    /** 대표 말고 이 상품이 든 조합의 수 */
    val otherCombinationCount: Int
)
