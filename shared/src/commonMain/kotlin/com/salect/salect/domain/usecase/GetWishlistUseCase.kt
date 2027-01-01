package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.WishlistItem
import com.salect.salect.domain.repository.WishlistRepository

class GetWishlistUseCase(private val wishlistRepository: WishlistRepository) {
    suspend operator fun invoke(): AppResult<List<WishlistItem>> =
        wishlistRepository.getItems()
}
