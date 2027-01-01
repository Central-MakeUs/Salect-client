package com.salect.salect.data.remote

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
internal data class TermsDto(
    val type: String,
    val version: String,
    val title: String,
    val url: String?,
    @SerialName("required")
    val isRequired: Boolean,
    val isAgreementNeeded: Boolean
)
