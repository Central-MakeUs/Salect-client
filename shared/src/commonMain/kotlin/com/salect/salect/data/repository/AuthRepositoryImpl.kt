package com.salect.salect.data.repository

import com.salect.salect.data.local.AuthSessionStore
import com.salect.salect.data.local.AuthTokens
import com.salect.salect.data.mapper.toAgreementDto
import com.salect.salect.data.mapper.toAppError
import com.salect.salect.data.mapper.toDto
import com.salect.salect.data.mapper.toSignInResult
import com.salect.salect.data.mapper.toTokens
import com.salect.salect.data.remote.AuthRemoteDataSource
import com.salect.salect.data.remote.RefreshTokenRequestDto
import com.salect.salect.data.remote.SignUpRequestDto
import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CurrentUser
import com.salect.salect.domain.model.SignInResult
import com.salect.salect.domain.model.SocialCredential
import com.salect.salect.domain.model.Terms
import com.salect.salect.domain.repository.AuthRepository
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.Flow
import kotlin.time.Instant

internal class AuthRepositoryImpl(
    private val remoteDataSource: AuthRemoteDataSource,
    private val sessionStore: AuthSessionStore
) : AuthRepository {
    private fun <T> endSession(result: T): AppResult<T> =
        when (val cleared = sessionStore.clear()) {
            is AppResult.Success -> AppResult.Success(result)
            is AppResult.Failure -> cleared
        }

    private fun toCurrentUser(tokens: AuthTokens?, now: Instant): AppResult<CurrentUser> =
        when {
            tokens == null -> AppResult.Success(CurrentUser.GUEST)
            now < tokens.refreshTokenExpiresAt -> AppResult.Success(CurrentUser.MEMBER)
            else -> endSession(CurrentUser.GUEST)
        }

    private suspend fun refresh(tokens: AuthTokens): AppResult<Boolean> {
        val refreshed = remoteDataSource.refresh(RefreshTokenRequestDto(tokens.refreshToken)).toTokens()

        return when (val saved = sessionStore.save(refreshed)) {
            is AppResult.Success -> AppResult.Success(true)
            is AppResult.Failure -> saved
        }
    }

    private suspend fun restore(tokens: AuthTokens?, now: Instant): AppResult<Boolean> =
        when {
            tokens == null -> AppResult.Success(false)
            now < tokens.accessTokenExpiresAt -> AppResult.Success(true)
            now < tokens.refreshTokenExpiresAt -> refresh(tokens)
            else -> endSession(false)
        }

    /** 서버가 재발급을 거절(401)한 때만 로그인을 끝낸다. */
    private fun toRestoreFailure(error: AppError): AppResult<Boolean> =
        if (error is AppError.Unauthorized) {
            endSession(false)
        } else {
            AppResult.Failure(error)
        }

    /** 토큰을 저장하지 못하면 로그인된 것으로 보지 않는다. */
    private fun saveSession(tokens: AuthTokens?, result: SignInResult): AppResult<SignInResult> =
        when (val saved = tokens?.let(sessionStore::save)) {
            is AppResult.Failure -> saved
            else -> AppResult.Success(result)
        }

    override suspend fun signIn(credential: SocialCredential): AppResult<SignInResult> =
        try {
            val response = remoteDataSource.signIn(credential.toDto())

            saveSession(response.tokens?.toTokens(), response.toSignInResult())
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            AppResult.Failure(e.toAppError())
        }

    override suspend fun signUp(signUpToken: String, agreedTerms: List<Terms>, name: String?): AppResult<Unit> =
        try {
            val request = SignUpRequestDto(signUpToken, agreedTerms.map { it.toAgreementDto() }, name)

            when (val saved = sessionStore.save(remoteDataSource.signUp(request).toTokens())) {
                is AppResult.Success -> AppResult.Success(Unit)
                is AppResult.Failure -> saved
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            AppResult.Failure(e.toAppError())
        }

    override suspend fun restoreSession(now: Instant): AppResult<Boolean> =
        try {
            when (val stored = sessionStore.load()) {
                is AppResult.Success -> restore(stored.data, now)
                is AppResult.Failure -> stored
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            toRestoreFailure(e.toAppError())
        }

    override suspend fun getCurrentUser(now: Instant): AppResult<CurrentUser> =
        when (val stored = sessionStore.load()) {
            is AppResult.Success -> toCurrentUser(stored.data, now)
            is AppResult.Failure -> stored
        }

    override fun observeCurrentUser(): Flow<CurrentUser> = sessionStore.currentUser
}
