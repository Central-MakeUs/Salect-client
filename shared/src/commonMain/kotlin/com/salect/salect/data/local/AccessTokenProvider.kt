package com.salect.salect.data.local

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.repository.AuthRepository
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlin.time.Clock
import kotlin.time.Instant

/** 로그인이 필요한 요청에 쓸 액세스 토큰을 준다. 만료됐으면 새로 받고, 동시에 불러도 재발급은 한 번만 한다. */
internal class AccessTokenProvider(
    private val authRepository: AuthRepository,
    private val tokenStore: AuthTokenStore,
    private val clock: Clock
) {
    private val mutex = Mutex()

    private fun loadToken(): AppResult<String> =
        when (val stored = tokenStore.load()) {
            is AppResult.Success -> stored.data?.let { AppResult.Success(it.accessToken) }
                ?: AppResult.Failure(AppError.Unauthorized())
            is AppResult.Failure -> stored
        }

    /** 그사이 다른 요청이 새 토큰을 받았으면 null */
    private fun findRejected(accessToken: String): AuthTokens? =
        (tokenStore.load() as? AppResult.Success)?.data?.takeIf { it.accessToken == accessToken }

    private suspend fun restore(now: Instant): AppResult<String> =
        when (val restored = authRepository.restoreSession(now)) {
            is AppResult.Success ->
                if (restored.data) loadToken() else AppResult.Failure(AppError.Unauthorized())
            is AppResult.Failure -> restored
        }

    suspend fun get(): AppResult<String> = mutex.withLock { restore(clock.now()) }

    /** 서버가 만료됐다고 답한 [rejected] 대신 쓸 토큰을 준다. */
    suspend fun renew(rejected: String): AppResult<String> =
        mutex.withLock {
            // 기기 시계가 느리면 아직 만료 전으로 보이므로, 만료 시각이 된 것으로 보고 새로 받게 한다.
            findRejected(rejected)?.let { restore(maxOf(clock.now(), it.accessTokenExpiresAt)) } ?: loadToken()
        }

    /** 서버가 더는 받아 주지 않는 [rejected]를 버려 로그인을 끝낸다. */
    suspend fun discard(rejected: String) {
        mutex.withLock {
            if (findRejected(rejected) != null) {
                tokenStore.clear()
            }
        }
    }
}
