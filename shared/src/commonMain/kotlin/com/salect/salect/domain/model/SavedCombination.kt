package com.salect.salect.domain.model

/** 저장한 조합 중 위시리스트가 쓰는 부분. */
data class SavedCombination(
    val id: Long,
    val kind: CombinationKind,
    val wishlistItemIds: List<Long>
)
