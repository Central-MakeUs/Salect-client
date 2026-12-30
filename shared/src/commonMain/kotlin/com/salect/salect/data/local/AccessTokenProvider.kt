package com.salect.salect.data.local

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.repository.AuthRepository
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlin.time.Clock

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

    suspend fun get(): AppResult<String> =
        mutex.withLock {
            when (val restored = authRepository.restoreSession(clock.now())) {
                is AppResult.Success ->
                    if (restored.data) loadToken() else AppResult.Failure(AppError.Unauthorized())
                is AppResult.Failure -> restored
            }
        }
}
