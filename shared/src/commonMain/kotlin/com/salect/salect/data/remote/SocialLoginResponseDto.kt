package com.salect.salect.data.remote

import kotlinx.serialization.Serializable

@Serializable
internal data class SocialLoginResponseDto(
    val status: String,
    val signupToken: String? = null,
    val tokens: TokenDto? = null
)
