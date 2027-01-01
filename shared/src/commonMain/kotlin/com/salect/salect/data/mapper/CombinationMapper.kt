package com.salect.salect.data.mapper

import com.salect.salect.data.remote.SavedCombinationDto
import com.salect.salect.domain.model.CombinationKind
import com.salect.salect.domain.model.SavedCombination

/** 앱이 모르는 종류가 와도 삭제 확인이 막히지 않도록 내가 만든 조합으로 본다. */
private fun combinationKindOf(kind: String): CombinationKind = when (kind) {
    "MAX_DISCOUNT" -> CombinationKind.MAX_DISCOUNT
    "MAX_COUNT" -> CombinationKind.MAX_ITEMS
    "VARIETY" -> CombinationKind.MAX_VARIETY
    "MUST_BUY_ONLY" -> CombinationKind.PINNED_ONLY
    else -> CombinationKind.CUSTOM
}

internal fun SavedCombinationDto.toDomain(): SavedCombination =
    SavedCombination(
        id = id,
        kind = combinationKindOf(kind),
        wishlistItemIds = items.map { it.wishlistItemId }
    )
