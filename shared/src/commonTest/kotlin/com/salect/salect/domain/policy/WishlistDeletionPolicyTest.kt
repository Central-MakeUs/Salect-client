package com.salect.salect.domain.policy

import com.salect.salect.domain.model.CombinationKind
import com.salect.salect.domain.model.SavedCombination
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class WishlistDeletionPolicyTest {
    private val policy = WishlistDeletionPolicy()

    private val combinations = listOf(
        SavedCombination(id = 1, kind = CombinationKind.MAX_DISCOUNT, wishlistItemIds = listOf(1, 2, 3)),
        SavedCombination(id = 2, kind = CombinationKind.CUSTOM, wishlistItemIds = listOf(3, 4))
    )

    private fun decide(vararg ids: Long) =
        policy.decide(ids.map { WishlistSamples.item(id = it) }, combinations)

    @Test
    fun `조합에 없는 상품은 확인할 것이 없다`() {
        val deletion = decide(8, 9)

        assertEquals(listOf<Long>(8, 9), deletion.itemIds)
        assertTrue(deletion.affectedItems.isEmpty())
        assertEquals(0, deletion.removedCombinationCount)
        assertFalse(deletion.hasRemainingCombination)
    }

    @Test
    fun `조합에 상품이 남으면 조합은 사라지지 않는다`() {
        val deletion = decide(1, 9)

        assertEquals(listOf(1L), deletion.affectedItems.map { it.item.id })
        assertEquals(CombinationKind.MAX_DISCOUNT, deletion.affectedItems.single().combinationKind)
        assertEquals(0, deletion.affectedItems.single().otherCombinationCount)
        assertEquals(0, deletion.removedCombinationCount)
        assertTrue(deletion.hasRemainingCombination)
    }

    @Test
    fun `조합이 사라지는 상품을 먼저 두고 그 조합을 대표로 삼는다`() {
        val deletion = decide(1, 3, 4)

        assertEquals(listOf<Long>(3, 4, 1), deletion.affectedItems.map { it.item.id })
        assertEquals(
            listOf(CombinationKind.CUSTOM, CombinationKind.CUSTOM, CombinationKind.MAX_DISCOUNT),
            deletion.affectedItems.map { it.combinationKind }
        )
        assertEquals(listOf(1, 0, 0), deletion.affectedItems.map { it.otherCombinationCount })
        assertEquals(1, deletion.removedCombinationCount)
        assertTrue(deletion.hasRemainingCombination)
    }

    @Test
    fun `모든 조합이 사라지면 남는 조합이 없다`() {
        val deletion = decide(1, 2, 3, 4)

        assertEquals(2, deletion.removedCombinationCount)
        assertFalse(deletion.hasRemainingCombination)
    }
}
