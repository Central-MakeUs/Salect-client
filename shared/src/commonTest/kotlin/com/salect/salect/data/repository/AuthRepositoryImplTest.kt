package com.salect.salect.data.repository

import com.salect.salect.data.local.AuthSessionStore
import com.salect.salect.data.local.AuthTokenStore
import com.salect.salect.data.local.AuthTokens
import com.salect.salect.data.remote.ApiClientFactory
import com.salect.salect.data.remote.AuthRemoteDataSource
import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CurrentUser
import com.salect.salect.domain.model.SignInResult
import com.salect.salect.domain.model.SocialCredential
import com.salect.salect.domain.model.SocialProvider
import com.salect.salect.domain.model.Terms
import io.ktor.client.engine.mock.MockEngine
import io.ktor.client.engine.mock.respond
import io.ktor.client.engine.mock.toByteArray
import io.ktor.http.HttpHeaders
import io.ktor.http.HttpStatusCode
import io.ktor.http.headersOf
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertTrue
import kotlin.time.Instant
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import kotlinx.io.IOException

class AuthRepositoryImplTest {
    private val savedTokens = mutableListOf<AuthTokens>()

    private val credential = SocialCredential(SocialProvider.KAKAO, idToken = "id-token", nonce = "nonce")

    private val now = Instant.parse("2026-12-30T05:00:00Z")

    private val loggedIn = """
        {"status":"LOGGED_IN","signupToken":null,"tokens":{
        "accessToken":"access","accessTokenExpiresAt":"2026-12-30T06:00:00Z",
        "refreshToken":"refresh","refreshTokenExpiresAt":"2027-01-29T05:30:00.123456Z"}}
    """.trimIndent()

    private fun repository(
        saveResult: AppResult<*> = AppResult.Success(Unit),
        engine: MockEngine
    ) = AuthRepositoryImpl(
        remoteDataSource = AuthRemoteDataSource(ApiClientFactory("api.example.com").create(engine)),
        sessionStore = AuthSessionStore(object : AuthTokenStore {
            override fun save(tokens: AuthTokens): AppResult<*> {
                savedTokens.add(tokens)
                return saveResult
            }

            override fun load(): AppResult<AuthTokens?> = AppResult.Success(savedTokens.lastOrNull())

            override fun clear(): AppResult<*> {
                savedTokens.clear()
                return AppResult.Success(Unit)
            }
        })
    )

    private fun respondWith(
        body: String,
        status: HttpStatusCode = HttpStatusCode.OK,
        contentType: String = "application/json"
    ) = MockEngine { respond(body, status, headersOf(HttpHeaders.ContentType, contentType)) }

    private fun saveTokens(accessExpiresAt: String, refreshExpiresAt: String) {
        savedTokens.add(
            AuthTokens("old-access", Instant.parse(accessExpiresAt), "old-refresh", Instant.parse(refreshExpiresAt))
        )
    }

    private suspend fun errorOf(engine: MockEngine): AppError =
        assertIs<AppResult.Failure>(repository(engine = engine).signIn(credential)).error

    private fun problem(status: Int, code: String) =
        respondWith("""{"status":$status,"code":"$code"}""", HttpStatusCode.fromValue(status), "application/problem+json")

    @Test
    fun `기존 회원이면 토큰을 저장하고 로그인한다`() = runTest {
        val engine = respondWith(loggedIn)
        val result = repository(engine = engine).signIn(credential)
        val request = engine.requestHistory.single()

        assertEquals(AppResult.Success(SignInResult.SignedIn), result)
        assertEquals("https://api.example.com/api/v1/auth/social/login", request.url.toString())
        assertEquals(
            """{"provider":"KAKAO","idToken":"id-token","nonce":"nonce"}""",
            request.body.toByteArray().decodeToString()
        )
        assertEquals("access", savedTokens.single().accessToken)
        assertEquals(Instant.parse("2027-01-29T05:30:00.123456Z"), savedTokens.single().refreshTokenExpiresAt)
    }

    @Test
    fun `가입하지 않은 계정이면 가입 토큰을 돌려주고 저장하지 않는다`() = runTest {
        val engine = respondWith("""{"status":"SIGNUP_REQUIRED","signupToken":"signup","tokens":null}""")

        assertEquals(
            AppResult.Success(SignInResult.SignUpRequired("signup")),
            repository(engine = engine).signIn(credential)
        )
        assertTrue(savedTokens.isEmpty())
    }

    @Test
    fun `토큰을 저장하지 못하면 로그인에 실패한다`() = runTest {
        val failure = AppResult.Failure(AppError.Unknown())

        assertEquals(failure, repository(failure, respondWith(loggedIn)).signIn(credential))
    }

    @Test
    fun `서버 오류를 종류별로 나누고 서버 코드는 원인에 남긴다`() = runTest {
        val unauthorized = errorOf(problem(401, "A005"))
        val unavailable = errorOf(problem(503, "A007"))

        assertIs<AppError.Unauthorized>(unauthorized)
        assertEquals("HTTP 401 A005", unauthorized.cause?.message)
        assertIs<AppError.NetworkError>(unavailable)
        assertTrue(unavailable.isRetryable)
        assertIs<AppError.ValidationFailed>(errorOf(problem(400, "C001")))
    }

    @Test
    fun `JSON이 아닌 서버 오류도 상태로 나눈다`() = runTest {
        assertIs<AppError.NetworkError>(
            errorOf(respondWith("<html></html>", HttpStatusCode.BadGateway, "text/html"))
        )
    }

    @Test
    fun `연결하지 못하면 네트워크 오류로 본다`() = runTest {
        assertIs<AppError.NetworkError>(errorOf(MockEngine { throw IOException("offline") }))
    }

    @Test
    fun `모르는 응답은 로그인으로 보지 않는다`() = runTest {
        assertIs<AppError.Unknown>(errorOf(respondWith("""{"status":"LOGGED_IN"}""")))
        assertIs<AppError.Unknown>(errorOf(respondWith("""{"unexpected":true}""")))
        assertTrue(savedTokens.isEmpty())
    }

    @Test
    fun `동의한 약관으로 가입하면 받은 토큰을 저장한다`() = runTest {
        val terms = listOf(Terms("SERVICE", "1", "이용약관", "https://example.com", isRequired = true))
        val engine = respondWith(
            """
                {"accessToken":"new-access","accessTokenExpiresAt":"2026-12-30T06:00:00Z",
                "refreshToken":"new-refresh","refreshTokenExpiresAt":"2027-01-29T05:00:00Z"}
            """.trimIndent()
        )

        assertEquals(AppResult.Success(Unit), repository(engine = engine).signUp("signup", terms, name = null))
        assertEquals("/api/v1/auth/signup", engine.requestHistory.single().url.encodedPath)
        assertEquals(
            """{"signupToken":"signup","agreements":[{"type":"SERVICE","version":"1"}],"name":null}""",
            engine.requestHistory.single().body.toByteArray().decodeToString()
        )
        assertEquals("new-access", savedTokens.single().accessToken)
    }

    @Test
    fun `가입 시간이 지나면 다시 로그인하도록 알린다`() = runTest {
        val result = repository(engine = problem(401, "A006")).signUp("signup", emptyList(), name = "이름")

        assertIs<AppError.Unauthorized>(assertIs<AppResult.Failure>(result).error)
        assertTrue(savedTokens.isEmpty())
    }

    @Test
    fun `저장된 로그인이 없으면 서버를 부르지 않는다`() = runTest {
        val engine = respondWith("{}")

        assertEquals(AppResult.Success(false), repository(engine = engine).restoreSession(now))
        assertTrue(engine.requestHistory.isEmpty())
    }

    @Test
    fun `액세스 토큰이 살아 있으면 그대로 쓴다`() = runTest {
        val engine = respondWith("{}")

        saveTokens("2026-12-30T05:00:01Z", "2027-01-29T05:00:00Z")
        assertEquals(AppResult.Success(true), repository(engine = engine).restoreSession(now))
        assertTrue(engine.requestHistory.isEmpty())
    }

    @Test
    fun `액세스 토큰이 만료되는 시각부터 새로 받아 저장한다`() = runTest {
        val engine = respondWith(
            """
                {"accessToken":"new-access","accessTokenExpiresAt":"2026-12-30T06:00:00Z",
                "refreshToken":"new-refresh","refreshTokenExpiresAt":"2027-01-29T05:00:00Z"}
            """.trimIndent()
        )

        saveTokens("2026-12-30T05:00:00Z", "2027-01-29T05:00:00Z")
        assertEquals(AppResult.Success(true), repository(engine = engine).restoreSession(now))
        assertEquals(
            """{"refreshToken":"old-refresh"}""",
            engine.requestHistory.single().body.toByteArray().decodeToString()
        )
        assertEquals("new-refresh", savedTokens.last().refreshToken)
    }

    @Test
    fun `재발급이 거절되거나 만료되면 토큰을 지운다`() = runTest {
        saveTokens("2026-12-30T04:00:00Z", "2027-01-29T05:00:00Z")
        assertEquals(AppResult.Success(false), repository(engine = problem(401, "A004")).restoreSession(now))
        assertTrue(savedTokens.isEmpty())

        saveTokens("2026-12-30T04:00:00Z", "2026-12-30T05:00:00Z")
        assertEquals(AppResult.Success(false), repository(engine = respondWith("{}")).restoreSession(now))
        assertTrue(savedTokens.isEmpty())
    }

    @Test
    fun `연결 문제로 재발급하지 못하면 토큰을 남긴다`() = runTest {
        val repository = repository(engine = problem(503, "C999"))

        saveTokens("2026-12-30T04:00:00Z", "2027-01-29T05:00:00Z")
        assertIs<AppError.NetworkError>(assertIs<AppResult.Failure>(repository.restoreSession(now)).error)
        assertEquals("old-refresh", savedTokens.single().refreshToken)
    }

    @Test
    fun `로그인 기간이 남았으면 서버를 부르지 않고 회원으로 본다`() = runTest {
        val engine = respondWith("{}")

        assertEquals(AppResult.Success(CurrentUser.GUEST), repository(engine = engine).getCurrentUser(now))
        saveTokens("2026-12-30T04:00:00Z", "2026-12-30T05:00:01Z")
        assertEquals(AppResult.Success(CurrentUser.MEMBER), repository(engine = engine).getCurrentUser(now))
        saveTokens("2026-12-30T04:00:00Z", "2026-12-30T05:00:00Z")
        assertEquals(AppResult.Success(CurrentUser.GUEST), repository(engine = engine).getCurrentUser(now))
        assertTrue(savedTokens.isEmpty())
        assertTrue(engine.requestHistory.isEmpty())
    }

    @Test
    fun `로그인하거나 로그인이 끝나면 현재 사용자를 알린다`() = runTest {
        val repository = repository(engine = respondWith(loggedIn))

        assertEquals(CurrentUser.GUEST, repository.observeCurrentUser().first())
        repository.signIn(credential)
        assertEquals(CurrentUser.MEMBER, repository.observeCurrentUser().first())
        repository.restoreSession(Instant.parse("2027-02-01T00:00:00Z"))
        assertEquals(CurrentUser.GUEST, repository.observeCurrentUser().first())
    }

    @Test
    fun `토큰을 저장하지 못하면 현재 사용자가 바뀌지 않는다`() = runTest {
        val repository = repository(AppResult.Failure(AppError.Unknown()), respondWith(loggedIn))

        repository.signIn(credential)
        assertEquals(CurrentUser.GUEST, repository.observeCurrentUser().first())
    }

    @Test
    fun `해석하지 못한 응답의 토큰을 원인에 남기지 않는다`() = runTest {
        val error = errorOf(respondWith("""{"status":"LOGGED_IN","tokens":{"accessToken":"secret-token"}}"""))
        val broken = errorOf(respondWith("""{"status":"LOGGED_IN","tokens":{"accessToken":"secret-token",,"""))

        assertFalse(error.cause.toString().contains("secret-token"))
        assertFalse(broken.cause.toString().contains("secret-token"))
    }

    @Test
    fun `취소는 오류로 바꾸지 않는다`() = runTest {
        assertFailsWith<CancellationException> {
            repository(engine = MockEngine { throw CancellationException("cancelled") }).signIn(credential)
        }
    }
}
