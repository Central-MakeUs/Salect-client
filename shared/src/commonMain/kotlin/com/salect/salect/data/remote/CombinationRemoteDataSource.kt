package com.salect.salect.data.remote

import io.ktor.client.HttpClient
import io.ktor.client.call.body
import io.ktor.client.request.bearerAuth
import io.ktor.client.request.get

internal class CombinationRemoteDataSource(private val client: HttpClient) {
    suspend fun getSavedCombinations(accessToken: String): SavedCombinationsResponseDto =
        client.get("combinations") { bearerAuth(accessToken) }.body()
}
