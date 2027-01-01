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

class GetCurrentUserUseCaseTest {
    private val requested = mutableListOf<Instant>()

    private val now = Instant.parse("2026-12-30T05:00:00Z")

    private fun useCase(result: AppResult<CurrentUser>) = GetCurrentUserUseCase(
        object : AuthRepository {
            override suspend fun signIn(credential: SocialCredential): AppResult<SignInResult> = error("쓰지 않는다")

            override suspend fun signUp(
                signUpToken: String,
                agreedTerms: List<Terms>,
                name: String?
            ): AppResult<Unit> = error("쓰지 않는다")

            override suspend fun restoreSession(now: Instant): AppResult<Boolean> = error("쓰지 않는다")

            override suspend fun getCurrentUser(now: Instant): AppResult<CurrentUser> {
                requested.add(now)
                return result
            }

            override fun observeCurrentUser(): Flow<CurrentUser> = error("쓰지 않는다")
        }
    )

    @Test
    fun `받은 시각으로 확인한 사용자를 그대로 돌려준다`() = runTest {
        val success = AppResult.Success(CurrentUser.MEMBER)

        assertEquals(success, useCase(success)(now))
        assertEquals(listOf(now), requested)
    }

    @Test
    fun `확인하지 못하면 오류를 돌려준다`() = runTest {
        val failure = AppResult.Failure(AppError.NetworkError())

        assertEquals(failure, useCase(failure)(now))
    }
}
