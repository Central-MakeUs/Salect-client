package com.salect.salect.data.remote

import kotlinx.serialization.Serializable

@Serializable
internal data class SocialLoginRequestDto(
    val provider: String,
    val idToken: String,
    val nonce: String
)
