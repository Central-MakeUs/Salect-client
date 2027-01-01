package com.salect.salect.domain.policy

import com.salect.salect.domain.model.SavedCombination
import com.salect.salect.domain.model.WishlistDeletion
import com.salect.salect.domain.model.WishlistDeletionItem
import com.salect.salect.domain.model.WishlistItem

/** 상품을 지우기 전에 확인이 필요한지, 무엇을 알려야 하는지 정한다. */
class WishlistDeletionPolicy {
    private fun toDeletionItem(
        item: WishlistItem,
        removed: List<SavedCombination>,
        remaining: List<SavedCombination>
    ): WishlistDeletionItem? {
        val combinations = (removed + remaining).filter { item.id in it.wishlistItemIds }

        return combinations.firstOrNull()?.let {
            WishlistDeletionItem(item, it.kind, otherCombinationCount = combinations.size - 1)
        }
    }

    fun decide(items: List<WishlistItem>, combinations: List<SavedCombination>): WishlistDeletion {
        val ids = items.map { it.id }.toSet()
        val (removed, remaining) = combinations
            .filter { combination -> combination.wishlistItemIds.any { it in ids } }
            .partition { combination -> ids.containsAll(combination.wishlistItemIds) }
        val affectedItems = items
            .mapNotNull { toDeletionItem(it, removed, remaining) }
            .sortedByDescending { affected -> removed.any { affected.item.id in it.wishlistItemIds } }

        return WishlistDeletion(
            itemIds = items.map { it.id },
            affectedItems = affectedItems,
            removedCombinationCount = removed.size,
            hasRemainingCombination = remaining.isNotEmpty()
        )
    }
}
