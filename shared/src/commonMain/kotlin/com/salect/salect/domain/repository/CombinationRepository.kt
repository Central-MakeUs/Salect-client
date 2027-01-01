package com.salect.salect.domain.repository

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.SavedCombination

interface CombinationRepository {
    /** 로그인하지 않았으면 `Unauthorized`로 실패한다. */
    suspend fun getSavedCombinations(): AppResult<List<SavedCombination>>
}
