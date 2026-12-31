package com.salect.salect.data.remote

import io.ktor.client.HttpClient
import io.ktor.client.call.body
import io.ktor.client.request.get

internal class TermsRemoteDataSource(private val client: HttpClient) {
    suspend fun getTerms(): List<TermsDto> = client.get("terms").body()
}
