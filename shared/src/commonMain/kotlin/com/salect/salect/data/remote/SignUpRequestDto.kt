package com.salect.salect.data.remote

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
internal data class SignUpRequestDto(
    @SerialName("signupToken")
    val signUpToken: String,
    val agreements: List<TermsAgreementDto>,
    val name: String?
)
