package com.salect.salect.domain.repository

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.WishlistItem

interface WishlistRepository {
    /** 로그인하지 않았으면 `Unauthorized`로 실패한다. */
    suspend fun getItems(): AppResult<List<WishlistItem>>

    /** 바뀐 상품을 돌려준다. */
    suspend fun updatePin(id: Long, isPinned: Boolean): AppResult<WishlistItem>

    /** 이미 없는 상품은 건너뛴다. */
    suspend fun deleteItems(ids: List<Long>): AppResult<Unit>
}
