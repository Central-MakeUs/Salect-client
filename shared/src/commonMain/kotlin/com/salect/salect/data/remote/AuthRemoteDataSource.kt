package com.salect.salect.data.remote

import io.ktor.client.HttpClient
import io.ktor.client.call.body
import io.ktor.client.request.post
import io.ktor.client.request.setBody

internal class AuthRemoteDataSource(private val client: HttpClient) {
    suspend fun signIn(request: SocialLoginRequestDto): SocialLoginResponseDto =
        client.post("auth/social/login") { setBody(request) }.body()

    suspend fun signUp(request: SignUpRequestDto): TokenDto =
        client.post("auth/signup") { setBody(request) }.body()

    suspend fun refresh(request: RefreshTokenRequestDto): TokenDto =
        client.post("auth/refresh") { setBody(request) }.body()
}
