package com.salect.salect.data.remote

import com.salect.salect.data.local.AccessTokenProvider
import com.salect.salect.data.mapper.toAppError
import com.salect.salect.domain.common.AppResult
import kotlinx.coroutines.CancellationException

/** 로그인이 필요한 요청을 보낸다. 토큰이 만료됐으면 새로 받아 한 번만 다시 보내고, 쓸 수 없으면 로그인을 끝낸다. */
internal class AuthorizedRequester(private val accessTokenProvider: AccessTokenProvider) {
    private suspend fun <T> send(
        token: AppResult<String>,
        block: suspend (accessToken: String) -> T
    ): AppResult<T> =
        when (token) {
            is AppResult.Success -> AppResult.Success(block(token.data))
            is AppResult.Failure -> token
        }

    private suspend fun <T> recover(
        error: ApiException,
        accessToken: String,
        block: suspend (accessToken: String) -> T
    ): AppResult<T> {
        if (error.code in INVALID_TOKEN_CODES) {
            accessTokenProvider.discard(accessToken)
        }
        return if (error.code == EXPIRED_TOKEN_CODE) {
            send(accessTokenProvider.renew(accessToken), block)
        } else {
            AppResult.Failure(error.toAppError())
        }
    }

    suspend fun <T> request(block: suspend (accessToken: String) -> T): AppResult<T> =
        try {
            val token = accessTokenProvider.get()

            try {
                send(token, block)
            } catch (e: ApiException) {
                recover(e, (token as AppResult.Success).data, block)
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            AppResult.Failure(e.toAppError())
        }

    private companion object {
        const val EXPIRED_TOKEN_CODE = "A003"

        val INVALID_TOKEN_CODES = setOf("A001", "A004")
    }
}
