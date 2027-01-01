package com.salect.salect.data.repository

import com.salect.salect.data.local.AccessTokenProvider
import com.salect.salect.data.local.AuthSessionStore
import com.salect.salect.data.local.AuthTokenStore
import com.salect.salect.data.local.AuthTokens
import com.salect.salect.data.remote.ApiClientFactory
import com.salect.salect.data.remote.AuthRemoteDataSource
import com.salect.salect.data.remote.AuthorizedRequester
import com.salect.salect.data.remote.CombinationRemoteDataSource
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CombinationKind
import com.salect.salect.domain.model.SavedCombination
import io.ktor.client.engine.mock.MockEngine
import io.ktor.client.engine.mock.respond
import io.ktor.http.HttpHeaders
import io.ktor.http.HttpStatusCode
import io.ktor.http.headersOf
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.time.Clock
import kotlin.time.Instant

class CombinationRepositoryImplTest {
    private fun repository(engine: MockEngine): CombinationRepositoryImpl {
        val client = ApiClientFactory("api.example.com").create(engine)
        val sessionStore = AuthSessionStore(object : AuthTokenStore {
            override fun save(tokens: AuthTokens): AppResult<*> = AppResult.Success(Unit)

            override fun load(): AppResult<AuthTokens?> =
                AppResult.Success(AuthTokens("access", Instant.DISTANT_FUTURE, "refresh", Instant.DISTANT_FUTURE))

            override fun clear(): AppResult<*> = AppResult.Success(Unit)
        })
        val authRepository = AuthRepositoryImpl(AuthRemoteDataSource(client), sessionStore)

        return CombinationRepositoryImpl(
            remoteDataSource = CombinationRemoteDataSource(client),
            authorizedRequester = AuthorizedRequester(AccessTokenProvider(authRepository, sessionStore, Clock.System))
        )
    }

    @Test
    fun `저장한 조합의 종류와 상품을 받는다`() = runTest {
        val body = """
            {"calculatedAt":"2026-12-30T05:00:00Z","maxCount":10,"combinations":[
            {"id":1,"kind":"MAX_COUNT","paymentAmount":1000,"items":[{"wishlistItemId":7,"name":"코트"},{"wishlistItemId":8}]},
            {"id":2,"kind":"NEW_KIND","items":[]}]}
        """.trimIndent()
        val engine = MockEngine {
            respond(body, HttpStatusCode.OK, headersOf(HttpHeaders.ContentType, "application/json"))
        }

        assertEquals(
            AppResult.Success(
                listOf(
                    SavedCombination(1, CombinationKind.MAX_ITEMS, listOf(7, 8)),
                    SavedCombination(2, CombinationKind.CUSTOM, emptyList())
                )
            ),
            repository(engine).getSavedCombinations()
        )
        assertEquals("/api/v1/combinations", engine.requestHistory.single().url.encodedPath)
        assertEquals("Bearer access", engine.requestHistory.single().headers[HttpHeaders.Authorization])
    }
}
