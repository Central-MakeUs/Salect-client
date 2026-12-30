package com.salect.salect.data.remote

import io.ktor.client.HttpClient
import io.ktor.client.call.body
import io.ktor.client.request.bearerAuth
import io.ktor.client.request.delete
import io.ktor.client.request.get
import io.ktor.client.request.parameter
import io.ktor.client.request.patch
import io.ktor.client.request.setBody

internal class WishlistRemoteDataSource(private val client: HttpClient) {
    suspend fun getItems(accessToken: String): WishlistResponseDto =
        client.get("wishlist-items") { bearerAuth(accessToken) }.body()

    suspend fun updatePin(accessToken: String, id: Long, request: WishlistPinRequestDto): WishlistItemDto =
        client.patch("wishlist-items/$id") {
            bearerAuth(accessToken)
            setBody(request)
        }.body()

    suspend fun deleteItems(accessToken: String, ids: List<Long>) {
        client.delete("wishlist-items") {
            bearerAuth(accessToken)
            parameter("ids", ids.joinToString(","))
        }
    }
}
