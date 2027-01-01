package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.WishlistDeletion
import com.salect.salect.domain.model.WishlistItem
import com.salect.salect.domain.policy.WishlistDeletionPolicy
import com.salect.salect.domain.repository.CombinationRepository

/** 상품을 지우면 저장한 조합이 어떻게 바뀌는지 확인한다. 아직 지우지는 않는다. */
class CheckWishlistDeletionUseCase(
    private val combinationRepository: CombinationRepository,
    private val wishlistDeletionPolicy: WishlistDeletionPolicy
) {
    suspend operator fun invoke(items: List<WishlistItem>): AppResult<WishlistDeletion> =
        when (val combinations = combinationRepository.getSavedCombinations()) {
            is AppResult.Success -> AppResult.Success(wishlistDeletionPolicy.decide(items, combinations.data))
            is AppResult.Failure -> combinations
        }
}
