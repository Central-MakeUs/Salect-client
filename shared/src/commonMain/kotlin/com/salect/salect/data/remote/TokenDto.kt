package com.salect.salect.data.remote

import kotlinx.serialization.Serializable

@Serializable
internal data class TokenDto(
    val accessToken: String,
    val accessTokenExpiresAt: String,
    val refreshToken: String,
    val refreshTokenExpiresAt: String
)
