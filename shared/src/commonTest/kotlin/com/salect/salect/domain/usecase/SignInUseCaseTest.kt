package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CurrentUser
import com.salect.salect.domain.model.SignInResult
import com.salect.salect.domain.model.SocialCredential
import com.salect.salect.domain.model.SocialProvider
import com.salect.salect.domain.model.Terms
import com.salect.salect.domain.repository.AuthRepository
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.time.Instant
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.test.runTest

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

            override suspend fun getCurrentUser(now: Instant): AppResult<CurrentUser> = error("쓰지 않는다")

            override fun observeCurrentUser(): Flow<CurrentUser> = error("쓰지 않는다")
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
