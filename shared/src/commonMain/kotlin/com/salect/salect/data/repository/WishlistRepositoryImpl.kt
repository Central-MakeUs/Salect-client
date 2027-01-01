package com.salect.salect.data.repository

import com.salect.salect.data.mapper.toDomain
import com.salect.salect.data.remote.AuthorizedRequester
import com.salect.salect.data.remote.WishlistPinRequestDto
import com.salect.salect.data.remote.WishlistRemoteDataSource
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.WishlistItem
import com.salect.salect.domain.repository.WishlistRepository

internal class WishlistRepositoryImpl(
    private val remoteDataSource: WishlistRemoteDataSource,
    private val authorizedRequester: AuthorizedRequester
) : WishlistRepository {
    override suspend fun getItems(): AppResult<List<WishlistItem>> =
        authorizedRequester.request { token -> remoteDataSource.getItems(token).items.map { it.toDomain() } }

    override suspend fun updatePin(id: Long, isPinned: Boolean): AppResult<WishlistItem> =
        authorizedRequester.request { token ->
            remoteDataSource.updatePin(token, id, WishlistPinRequestDto(isPinned)).toDomain()
        }

    override suspend fun deleteItems(ids: List<Long>): AppResult<Unit> =
        authorizedRequester.request { token -> remoteDataSource.deleteItems(token, ids) }
}
