package com.salect.salect.data.remote

import kotlinx.serialization.Serializable

@Serializable
internal data class RefreshTokenRequestDto(val refreshToken: String)
