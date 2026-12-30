package com.salect.salect.domain.repository

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.Terms

interface TermsRepository {
    suspend fun getTerms(): AppResult<List<Terms>>
}
