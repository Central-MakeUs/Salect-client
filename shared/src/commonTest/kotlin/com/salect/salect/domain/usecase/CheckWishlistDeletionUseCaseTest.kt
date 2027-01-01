package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CombinationKind
import com.salect.salect.domain.model.SavedCombination
import com.salect.salect.domain.model.WishlistDeletion
import com.salect.salect.domain.policy.WishlistDeletionPolicy
import com.salect.salect.domain.policy.WishlistSamples
import com.salect.salect.domain.repository.CombinationRepository
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertIs

class CheckWishlistDeletionUseCaseTest {
    private fun useCase(result: AppResult<List<SavedCombination>>) = CheckWishlistDeletionUseCase(
        combinationRepository = object : CombinationRepository {
            override suspend fun getSavedCombinations(): AppResult<List<SavedCombination>> = result
        },
        wishlistDeletionPolicy = WishlistDeletionPolicy()
    )

    @Test
    fun `저장한 조합으로 영향을 확인한다`() = runTest {
        val combination = SavedCombination(id = 1, kind = CombinationKind.MAX_VARIETY, wishlistItemIds = listOf(1))
        val result = useCase(AppResult.Success(listOf(combination)))(listOf(WishlistSamples.item(id = 1)))

        assertEquals(1, assertIs<AppResult.Success<WishlistDeletion>>(result).data.removedCombinationCount)
    }

    @Test
    fun `조합을 받지 못하면 실패를 돌려준다`() = runTest {
        val failure = AppResult.Failure(AppError.NetworkError())

        assertEquals(failure, useCase(failure)(listOf(WishlistSamples.item(id = 1))))
    }
}
