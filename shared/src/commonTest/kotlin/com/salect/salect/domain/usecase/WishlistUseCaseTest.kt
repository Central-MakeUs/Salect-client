package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.WishlistItem
import com.salect.salect.domain.policy.WishlistSamples
import com.salect.salect.domain.repository.WishlistRepository
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals

class WishlistUseCaseTest {
    private val requested = mutableListOf<String>()

    private val item = WishlistSamples.item(id = 1)

    private val failure = AppResult.Failure(AppError.NetworkError())

    private fun repository(isSuccess: Boolean) = object : WishlistRepository {
        override suspend fun getItems(): AppResult<List<WishlistItem>> {
            requested.add("조회")
            return if (isSuccess) AppResult.Success(listOf(item)) else failure
        }

        override suspend fun updatePin(id: Long, isPinned: Boolean): AppResult<WishlistItem> {
            requested.add("고정 $id $isPinned")
            return if (isSuccess) AppResult.Success(item) else failure
        }

        override suspend fun deleteItems(ids: List<Long>): AppResult<Unit> {
            requested.add("삭제 $ids")
            return if (isSuccess) AppResult.Success(Unit) else failure
        }
    }

    @Test
    fun `받은 값으로 요청하고 결과를 그대로 돌려준다`() = runTest {
        val repository = repository(isSuccess = true)

        assertEquals(AppResult.Success(listOf(item)), GetWishlistUseCase(repository)())
        assertEquals(AppResult.Success(item), UpdateWishlistPinUseCase(repository)(id = 1, isPinned = true))
        assertEquals(AppResult.Success(Unit), DeleteWishlistItemsUseCase(repository)(listOf(1, 2)))
        assertEquals(listOf("조회", "고정 1 true", "삭제 [1, 2]"), requested)
    }

    @Test
    fun `실패하면 오류를 돌려준다`() = runTest {
        val repository = repository(isSuccess = false)

        assertEquals(failure, GetWishlistUseCase(repository)())
        assertEquals(failure, UpdateWishlistPinUseCase(repository)(id = 1, isPinned = true))
        assertEquals(failure, DeleteWishlistItemsUseCase(repository)(listOf(1)))
    }
}
