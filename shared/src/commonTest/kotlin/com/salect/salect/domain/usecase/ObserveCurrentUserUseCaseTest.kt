package com.salect.salect.domain.usecase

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
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.test.runTest

class ObserveCurrentUserUseCaseTest {
    private fun useCase(users: Flow<CurrentUser>) = ObserveCurrentUserUseCase(
        object : AuthRepository {
            override suspend fun signIn(credential: SocialCredential): AppResult<SignInResult> = error("쓰지 않는다")

            override suspend fun signUp(
                signUpToken: String,
                agreedTerms: List<Terms>,
                name: String?
            ): AppResult<Unit> = error("쓰지 않는다")

            override suspend fun restoreSession(now: Instant): AppResult<Boolean> = error("쓰지 않는다")

            override suspend fun getCurrentUser(now: Instant): AppResult<CurrentUser> = error("쓰지 않는다")

            override fun observeCurrentUser(): Flow<CurrentUser> = users
        }
    )

    @Test
    fun `사용자가 바뀔 때마다 순서대로 알린다`() = runTest {
        val users = listOf(CurrentUser.GUEST, CurrentUser.MEMBER, CurrentUser.GUEST)

        assertEquals(users, useCase(flowOf(*users.toTypedArray()))().toList())
    }
}
