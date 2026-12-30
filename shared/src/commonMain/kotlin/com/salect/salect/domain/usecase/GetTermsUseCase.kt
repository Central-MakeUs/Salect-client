package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.Terms
import com.salect.salect.domain.repository.TermsRepository

class GetTermsUseCase(
    private val termsRepository: TermsRepository
) {
    suspend operator fun invoke(): AppResult<List<Terms>> = termsRepository.getTerms()
}
