package com.salect.salect.data.remote

import kotlinx.serialization.Serializable

@Serializable
internal data class TermsAgreementDto(
    val type: String,
    val version: String
)
