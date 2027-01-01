package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.repository.WishlistRepository

class DeleteWishlistItemsUseCase(private val wishlistRepository: WishlistRepository) {
    suspend operator fun invoke(ids: List<Long>): AppResult<Unit> =
        wishlistRepository.deleteItems(ids)
}
