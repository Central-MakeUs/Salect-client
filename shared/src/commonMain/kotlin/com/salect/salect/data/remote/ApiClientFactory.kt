package com.salect.salect.data.remote

import io.ktor.client.HttpClient
import io.ktor.client.HttpClientConfig
import io.ktor.client.engine.HttpClientEngine
import io.ktor.client.plugins.HttpResponseValidator
import io.ktor.client.plugins.HttpTimeout
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.client.plugins.defaultRequest
import io.ktor.client.statement.HttpResponse
import io.ktor.client.statement.bodyAsText
import io.ktor.http.ContentType
import io.ktor.http.URLProtocol
import io.ktor.http.contentType
import io.ktor.http.isSuccess
import io.ktor.http.path
import io.ktor.serialization.kotlinx.json.json
import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.Json

/** 우리 서버를 부르는 HTTP 클라이언트를 만든다. 오류 응답은 [ApiException]으로 던진다. */
internal class ApiClientFactory(private val host: String) {
    private val json = Json { ignoreUnknownKeys = true }

    /** 앞단 프록시가 JSON이 아닌 오류를 줄 수 있어, 코드를 못 읽으면 상태만 남긴다. */
    private suspend fun toException(response: HttpResponse): ApiException {
        val code = try {
            json.decodeFromString<ErrorDto>(response.bodyAsText()).code
        } catch (_: SerializationException) {
            null
        }

        return ApiException(response.status.value, code)
    }

    private fun configure(config: HttpClientConfig<*>) {
        config.install(ContentNegotiation) { json(json) }
        config.install(HttpTimeout) { requestTimeoutMillis = REQUEST_TIMEOUT_MILLIS }
        config.defaultRequest {
            url {
                protocol = URLProtocol.HTTPS
                host = this@ApiClientFactory.host
                path("api/v1/")
            }
            contentType(ContentType.Application.Json)
        }
        config.HttpResponseValidator {
            validateResponse { response ->
                if (!response.status.isSuccess()) {
                    throw toException(response)
                }
            }
        }
    }

    fun create(): HttpClient = HttpClient { configure(this) }

    fun create(engine: HttpClientEngine): HttpClient = HttpClient(engine) { configure(this) }

    private companion object {
        /** 서버가 쉬다가 깨어나면 첫 응답에 15초쯤 걸린다. */
        const val REQUEST_TIMEOUT_MILLIS = 30_000L
    }
}
