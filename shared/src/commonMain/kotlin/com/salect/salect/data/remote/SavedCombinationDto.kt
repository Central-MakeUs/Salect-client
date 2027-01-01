package com.salect.salect.data.remote

import kotlinx.serialization.Serializable

/** 서버 응답 중 위시리스트가 쓰는 부분. */
@Serializable
internal data class SavedCombinationDto(
    val id: Long,
    val kind: String,
    val items: List<CombinationItemDto>
)
