package com.salect.salect.data.repository

import com.salect.salect.data.local.AccessTokenProvider
import com.salect.salect.data.mapper.toAppError
import com.salect.salect.data.mapper.toDomain
import com.salect.salect.data.remote.WishlistPinRequestDto
import com.salect.salect.data.remote.WishlistRemoteDataSource
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.WishlistItem
import com.salect.salect.domain.repository.WishlistRepository
import kotlinx.coroutines.CancellationException

internal class WishlistRepositoryImpl(
    private val remoteDataSource: WishlistRemoteDataSource,
    private val accessTokenProvider: AccessTokenProvider
) : WishlistRepository {
    private suspend fun <T> request(block: suspend (accessToken: String) -> T): AppResult<T> =
        try {
            when (val token = accessTokenProvider.get()) {
                is AppResult.Success -> AppResult.Success(block(token.data))
                is AppResult.Failure -> token
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            AppResult.Failure(e.toAppError())
        }

    override suspend fun getItems(): AppResult<List<WishlistItem>> =
        request { token -> remoteDataSource.getItems(token).items.map { it.toDomain() } }

    override suspend fun updatePin(id: Long, isPinned: Boolean): AppResult<WishlistItem> =
        request { token -> remoteDataSource.updatePin(token, id, WishlistPinRequestDto(isPinned)).toDomain() }

    override suspend fun deleteItems(ids: List<Long>): AppResult<Unit> =
        request { token -> remoteDataSource.deleteItems(token, ids) }
}
