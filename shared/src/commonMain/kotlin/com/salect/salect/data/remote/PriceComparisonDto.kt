package com.salect.salect.data.remote

import kotlinx.serialization.Serializable

@Serializable
internal data class PriceComparisonDto(
    val reliability: String,
    val lowestPrice: Long? = null,
    val lowestRecordedOn: String? = null,
    val discountRate: Int? = null
)
