package com.salect.salect.data.repository

import com.salect.salect.data.local.AccessTokenProvider
import com.salect.salect.data.local.AuthSessionStore
import com.salect.salect.data.local.AuthTokenStore
import com.salect.salect.data.local.AuthTokens
import com.salect.salect.data.remote.ApiClientFactory
import com.salect.salect.data.remote.AuthRemoteDataSource
import com.salect.salect.data.remote.AuthorizedRequester
import com.salect.salect.data.remote.WishlistRemoteDataSource
import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.PriceReliability
import com.salect.salect.domain.model.ProductCategory
import com.salect.salect.domain.model.WishlistItem
import io.ktor.client.engine.mock.MockEngine
import io.ktor.client.engine.mock.respond
import io.ktor.client.engine.mock.toByteArray
import io.ktor.http.HttpHeaders
import io.ktor.http.HttpMethod
import io.ktor.http.HttpStatusCode
import io.ktor.http.headersOf
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertIs
import kotlin.test.assertTrue
import kotlin.time.Clock
import kotlin.time.Instant
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.test.runTest
import kotlinx.io.IOException

class WishlistRepositoryImplTest {
    private var tokens: AuthTokens? = tokens(accessExpiresAt = "2026-12-30T06:00:00Z")

    private val item = """
        {"id":7,"brand":null,"name":"울 블렌드 싱글 코트","category":"OUTER","salePrice":139000,"isMustBuy":true,
        "addedAt":"2026-12-29T05:00:00.123456Z","colorName":"블랙",
        "priceComparison":{"reliability":"OBSERVED","lowestPrice":145000,"lowestRecordedOn":"2026-12-02","discountRate":4}}
    """.trimIndent()

    private val newItem = """
        {"id":8,"name":"새 분류","category":"HAT","salePrice":1000,"isMustBuy":false,"addedAt":"2026-12-29T05:00:00Z",
        "priceComparison":{"reliability":"INSUFFICIENT","lowestPrice":null,"lowestRecordedOn":null,"discountRate":null}}
    """.trimIndent()

    private val refreshed = """
        {"accessToken":"new-access","accessTokenExpiresAt":"2026-12-30T07:00:00Z",
        "refreshToken":"new-refresh","refreshTokenExpiresAt":"2027-01-29T05:30:00Z"}
    """.trimIndent()

    private fun tokens(accessExpiresAt: String) = AuthTokens(
        accessToken = "access",
        accessTokenExpiresAt = Instant.parse(accessExpiresAt),
        refreshToken = "refresh",
        refreshTokenExpiresAt = Instant.parse("2027-01-29T05:30:00Z")
    )

    private fun repository(engine: MockEngine): WishlistRepositoryImpl {
        val client = ApiClientFactory("api.example.com").create(engine)
        val tokenStore = object : AuthTokenStore {
            override fun save(tokens: AuthTokens): AppResult<*> {
                this@WishlistRepositoryImplTest.tokens = tokens
                return AppResult.Success(Unit)
            }

            override fun load(): AppResult<AuthTokens?> = AppResult.Success(tokens)

            override fun clear(): AppResult<*> {
                tokens = null
                return AppResult.Success(Unit)
            }
        }
        val clock = object : Clock {
            override fun now(): Instant = Instant.parse("2026-12-30T05:00:00Z")
        }
        val sessionStore = AuthSessionStore(tokenStore)

        return WishlistRepositoryImpl(
            remoteDataSource = WishlistRemoteDataSource(client),
            authorizedRequester = AuthorizedRequester(
                AccessTokenProvider(
                    authRepository = AuthRepositoryImpl(AuthRemoteDataSource(client), sessionStore),
                    tokenStore = sessionStore,
                    clock = clock
                )
            )
        )
    }

    private fun respondWith(body: String, status: HttpStatusCode = HttpStatusCode.OK) =
        MockEngine { respond(body, status, headersOf(HttpHeaders.ContentType, "application/json")) }

    /** 처음 받은 액세스 토큰만 [code]로 거절하는 서버 */
    private fun rejectOldToken(code: String) = MockEngine { request ->
        val headers = headersOf(HttpHeaders.ContentType, "application/json")

        when {
            request.url.encodedPath.endsWith("auth/refresh") -> respond(refreshed, HttpStatusCode.OK, headers)
            request.headers[HttpHeaders.Authorization] == "Bearer new-access" ->
                respond("""{"items":[$item]}""", HttpStatusCode.OK, headers)
            else -> respond("""{"code":"$code"}""", HttpStatusCode.Unauthorized, headers)
        }
    }

    private suspend fun errorOf(engine: MockEngine): AppError =
        assertIs<AppResult.Failure>(repository(engine).getItems()).error

    @Test
    fun `토큰을 넣어 목록을 받고 도메인 값으로 바꾼다`() = runTest {
        val engine = respondWith("""{"items":[$item,$newItem]}""")
        val items = assertIs<AppResult.Success<List<WishlistItem>>>(repository(engine).getItems()).data
        val request = engine.requestHistory.single()

        assertEquals("https://api.example.com/api/v1/wishlist-items", request.url.toString())
        assertEquals("Bearer access", request.headers[HttpHeaders.Authorization])
        assertEquals(listOf(7L, 8L), items.map { it.id })
        assertEquals(139_000, items.first().salePrice)
        assertTrue(items.first().isPinned)
        assertEquals(PriceReliability.OBSERVED, items.first().priceComparison.reliability)
        assertEquals(145_000, items.first().priceComparison.lowestRecordedPrice)
        assertEquals(4, items.first().priceComparison.realDiscountRate)
        assertEquals(ProductCategory.ETC, items.last().category)
    }

    @Test
    fun `고정 여부만 바꿔 보낸다`() = runTest {
        val engine = respondWith(item)
        val result = repository(engine).updatePin(id = 7, isPinned = true)
        val request = engine.requestHistory.single()

        assertIs<AppResult.Success<WishlistItem>>(result)
        assertEquals(HttpMethod.Patch, request.method)
        assertEquals("/api/v1/wishlist-items/7", request.url.encodedPath)
        assertEquals("""{"isMustBuy":true}""", request.body.toByteArray().decodeToString())
    }

    @Test
    fun `여러 상품을 한 번에 지운다`() = runTest {
        val engine = MockEngine { respond("", HttpStatusCode.NoContent) }
        val result = repository(engine).deleteItems(listOf(7, 8))
        val request = engine.requestHistory.single()

        assertEquals(AppResult.Success(Unit), result)
        assertEquals(HttpMethod.Delete, request.method)
        assertEquals("7,8", request.url.parameters["ids"])
    }

    @Test
    fun `로그인하지 않았으면 서버를 부르지 않는다`() = runTest {
        val engine = respondWith("{}")

        tokens = null

        assertIs<AppError.Unauthorized>(errorOf(engine))
        assertTrue(engine.requestHistory.isEmpty())
    }

    @Test
    fun `토큰이 만료됐으면 동시에 불러도 한 번만 새로 받아 쓴다`() = runTest {
        val engine = MockEngine { request ->
            val body = if (request.url.encodedPath.endsWith("auth/refresh")) refreshed else """{"items":[]}"""

            respond(body, HttpStatusCode.OK, headersOf(HttpHeaders.ContentType, "application/json"))
        }
        val repository = repository(engine)

        tokens = tokens(accessExpiresAt = "2026-12-30T04:00:00Z")
        List(3) { async { repository.getItems() } }.awaitAll().forEach { assertIs<AppResult.Success<*>>(it) }

        assertEquals(1, engine.requestHistory.count { it.url.encodedPath.endsWith("auth/refresh") })
        assertEquals(
            List(3) { "Bearer new-access" },
            engine.requestHistory
                .filterNot { it.url.encodedPath.endsWith("auth/refresh") }
                .map { it.headers[HttpHeaders.Authorization] }
        )
    }

    @Test
    fun `상품 쿠폰이 있으면 판매가는 그대로 두고 쿠폰을 쓴 가격을 보여 준다`() = runTest {
        val coupon = item.replace("\"salePrice\":139000", "\"salePrice\":139000,\"couponPrice\":120000")
        val result = repository(respondWith("""{"items":[$coupon]}""")).getItems()
        val product = assertIs<AppResult.Success<List<WishlistItem>>>(result).data.single()

        assertEquals(139_000, product.salePrice)
        assertEquals(120_000, product.displayPrice)
    }

    @Test
    fun `서버가 만료됐다고 하면 한 번만 새로 받아 다시 보낸다`() = runTest {
        val engine = rejectOldToken("A003")
        val repository = repository(engine)

        List(3) { async { repository.getItems() } }.awaitAll().forEach { assertIs<AppResult.Success<*>>(it) }
        assertEquals(1, engine.requestHistory.count { it.url.encodedPath.endsWith("auth/refresh") })
        assertEquals("new-access", tokens?.accessToken)
    }

    @Test
    fun `새 토큰도 만료됐다고 하면 더 보내지 않는다`() = runTest {
        val engine = MockEngine { request ->
            val isRefresh = request.url.encodedPath.endsWith("auth/refresh")

            respond(
                if (isRefresh) refreshed else """{"code":"A003"}""",
                if (isRefresh) HttpStatusCode.OK else HttpStatusCode.Unauthorized,
                headersOf(HttpHeaders.ContentType, "application/json")
            )
        }

        assertIs<AppError.Unauthorized>(errorOf(engine))
        assertEquals(3, engine.requestHistory.size)
    }

    @Test
    fun `서버가 토큰을 받아 주지 않으면 로그인을 끝낸다`() = runTest {
        listOf("A001", "A004").forEach { code ->
            val engine = rejectOldToken(code)

            tokens = tokens(accessExpiresAt = "2026-12-30T06:00:00Z")
            assertIs<AppError.Unauthorized>(errorOf(engine))
            assertEquals(null, tokens)
            assertEquals(1, engine.requestHistory.size)
        }
    }

    @Test
    fun `실패를 AppError로 바꾼다`() = runTest {
        assertIs<AppError.Unauthorized>(errorOf(respondWith("{}", HttpStatusCode.Unauthorized)))
        assertIs<AppError.NetworkError>(errorOf(MockEngine { throw IOException("끊김") }))
        assertIs<AppError.Unknown>(errorOf(respondWith("{}")))
    }

    @Test
    fun `취소는 삼키지 않는다`() = runTest {
        assertFailsWith<CancellationException> {
            repository(MockEngine { throw CancellationException("취소") }).getItems()
        }
    }
}
