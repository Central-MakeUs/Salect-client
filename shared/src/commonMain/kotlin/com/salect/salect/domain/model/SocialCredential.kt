package com.salect.salect.domain.model

/** 소셜 SDK로 로그인해 받은 증명. [nonce]는 로그인을 요청할 때 넣은 문자열 그대로다. */
data class SocialCredential(
    val provider: SocialProvider,
    val idToken: String,
    val nonce: String
)
