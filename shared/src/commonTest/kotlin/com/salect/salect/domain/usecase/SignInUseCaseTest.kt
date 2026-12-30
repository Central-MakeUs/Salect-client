package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.SignInResult
import com.salect.salect.domain.model.SocialCredential
import com.salect.salect.domain.model.SocialProvider
import com.salect.salect.domain.model.Terms
import com.salect.salect.domain.repository.AuthRepository
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.time.Instant

class SignInUseCaseTest {
    private val requested = mutableListOf<SocialCredential>()

    private val credential = SocialCredential(SocialProvider.APPLE, idToken = "id-token", nonce = "nonce")

    private fun useCase(result: AppResult<SignInResult>) = SignInUseCase(
        object : AuthRepository {
            override suspend fun signIn(credential: SocialCredential): AppResult<SignInResult> {
                requested.add(credential)
                return result
            }

            override suspend fun signUp(
                signUpToken: String,
                agreedTerms: List<Terms>,
                name: String?
            ): AppResult<Unit> = AppResult.Success(Unit)

            override suspend fun restoreSession(now: Instant): AppResult<Boolean> = AppResult.Success(false)
        }
    )

    @Test
    fun `받은 증명으로 로그인하고 결과를 그대로 돌려준다`() = runTest {
        val success = AppResult.Success(SignInResult.SignedIn)

        assertEquals(success, useCase(success)(credential))
        assertEquals(listOf(credential), requested)
    }

    @Test
    fun `로그인에 실패하면 오류를 돌려준다`() = runTest {
        val failure = AppResult.Failure(AppError.NetworkError())

        assertEquals(failure, useCase(failure)(credential))
    }
}
