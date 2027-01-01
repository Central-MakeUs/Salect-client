package com.salect.salect.data.repository

import com.salect.salect.data.remote.ApiClientFactory
import com.salect.salect.data.remote.TermsRemoteDataSource
import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.Terms
import io.ktor.client.engine.mock.MockEngine
import io.ktor.client.engine.mock.respond
import io.ktor.http.HttpHeaders
import io.ktor.http.HttpStatusCode
import io.ktor.http.headersOf
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertIs

class TermsRepositoryImplTest {
    private fun repository(status: HttpStatusCode, body: String): TermsRepositoryImpl {
        val engine = MockEngine { respond(body, status, headersOf(HttpHeaders.ContentType, "application/json")) }

        return TermsRepositoryImpl(TermsRemoteDataSource(ApiClientFactory("example.com").create(engine)))
    }

    @Test
    fun `약관 목록을 받은 순서대로 돌려준다`() = runTest {
        val body = """
            [{"type":"SERVICE","version":"2","title":"이용약관","url":"https://example.com/s",
            "required":true,"isAgreementNeeded":true},
            {"type":"AGE_OVER_14","version":"1","title":"만 14세 이상","url":null,
            "required":true,"isAgreementNeeded":true},
            {"type":"PRIVACY","version":"1","title":"개인정보","url":"https://example.com/p",
            "required":false,"isAgreementNeeded":false}]
        """.trimIndent()

        assertEquals(
            AppResult.Success(
                listOf(
                    Terms("SERVICE", "2", "이용약관", "https://example.com/s", isRequired = true, isAgreementNeeded = true),
                    Terms("AGE_OVER_14", "1", "만 14세 이상", url = null, isRequired = true, isAgreementNeeded = true),
                    Terms("PRIVACY", "1", "개인정보", "https://example.com/p", isRequired = false, isAgreementNeeded = false)
                )
            ),
            repository(HttpStatusCode.OK, body).getTerms()
        )
    }

    @Test
    fun `서버 오류면 다시 시도할 수 있는 실패를 돌려준다`() = runTest {
        val result = repository(HttpStatusCode.ServiceUnavailable, "").getTerms()

        assertIs<AppError.NetworkError>(assertIs<AppResult.Failure>(result).error)
    }
}
