package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.Terms
import com.salect.salect.domain.repository.TermsRepository
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals

class GetTermsUseCaseTest {
    private fun useCase(result: AppResult<List<Terms>>) = GetTermsUseCase(
        object : TermsRepository {
            override suspend fun getTerms(): AppResult<List<Terms>> = result
        }
    )

    @Test
    fun `약관 목록이나 오류를 그대로 돌려준다`() = runTest {
        val success = AppResult.Success(listOf(Terms("SERVICE", "1", "이용약관", "https://example.com", true, true)))
        val failure = AppResult.Failure(AppError.NetworkError())

        assertEquals(success, useCase(success)())
        assertEquals(failure, useCase(failure)())
    }
}
