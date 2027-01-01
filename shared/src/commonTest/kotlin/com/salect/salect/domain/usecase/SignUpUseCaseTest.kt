package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CurrentUser
import com.salect.salect.domain.model.SignInResult
import com.salect.salect.domain.model.SocialCredential
import com.salect.salect.domain.model.Terms
import com.salect.salect.domain.repository.AuthRepository
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.time.Instant
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.test.runTest

class SignUpUseCaseTest {
    private val requested = mutableListOf<Triple<String, List<Terms>, String?>>()

    private val terms = listOf(Terms("SERVICE", "1", "이용약관", "https://example.com", isRequired = true))

    private fun useCase(result: AppResult<Unit>) = SignUpUseCase(
        object : AuthRepository {
            override suspend fun signIn(credential: SocialCredential): AppResult<SignInResult> =
                AppResult.Success(SignInResult.SignedIn)

            override suspend fun signUp(
                signUpToken: String,
                agreedTerms: List<Terms>,
                name: String?
            ): AppResult<Unit> {
                requested.add(Triple(signUpToken, agreedTerms, name))
                return result
            }

            override suspend fun restoreSession(now: Instant): AppResult<Boolean> = AppResult.Success(false)

            override suspend fun getCurrentUser(now: Instant): AppResult<CurrentUser> = error("쓰지 않는다")

            override fun observeCurrentUser(): Flow<CurrentUser> = error("쓰지 않는다")
        }
    )

    @Test
    fun `동의한 약관과 이름으로 가입한다`() = runTest {
        val success = AppResult.Success(Unit)

        assertEquals(success, useCase(success)("signup", terms, "이름"))
        assertEquals(Triple("signup", terms, "이름"), requested.single())
    }

    @Test
    fun `가입에 실패하면 오류를 돌려준다`() = runTest {
        val failure = AppResult.Failure(AppError.Unauthorized())

        assertEquals(failure, useCase(failure)("signup", terms, null))
    }
}
