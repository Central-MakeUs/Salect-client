package com.salect.salect.data.mapper

import com.salect.salect.data.local.AuthTokens
import com.salect.salect.data.remote.SocialLoginRequestDto
import com.salect.salect.data.remote.SocialLoginResponseDto
import com.salect.salect.data.remote.TokenDto
import com.salect.salect.domain.model.SignInResult
import com.salect.salect.domain.model.SocialCredential
import kotlin.time.Instant

private const val STATUS_LOGGED_IN = "LOGGED_IN"

private const val STATUS_SIGNUP_REQUIRED = "SIGNUP_REQUIRED"

internal fun SocialCredential.toDto(): SocialLoginRequestDto =
    SocialLoginRequestDto(provider = provider.name, idToken = idToken, nonce = nonce)

internal fun SocialLoginResponseDto.toSignInResult(): SignInResult =
    when {
        status == STATUS_LOGGED_IN && tokens != null -> SignInResult.SignedIn
        status == STATUS_SIGNUP_REQUIRED && signupToken != null -> SignInResult.SignUpRequired(signupToken)
        else -> throw IllegalStateException("로그인 응답을 해석할 수 없음: $status")
    }

internal fun TokenDto.toTokens(): AuthTokens =
    AuthTokens(
        accessToken = accessToken,
        accessTokenExpiresAt = Instant.parse(accessTokenExpiresAt),
        refreshToken = refreshToken,
        refreshTokenExpiresAt = Instant.parse(refreshTokenExpiresAt)
    )
