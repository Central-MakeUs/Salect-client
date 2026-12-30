package com.salect.salect.data.remote

import kotlinx.serialization.Serializable

@Serializable
internal data class WishlistResponseDto(val items: List<WishlistItemDto>)
