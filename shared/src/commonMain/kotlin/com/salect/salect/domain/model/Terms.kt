package com.salect.salect.domain.model

/** 가입할 때 보여 줄 약관. 종류와 버전은 서버가 정한 값을 그대로 돌려보낸다. */
data class Terms(
    val type: String,
    val version: String,
    val title: String,
    val url: String,
    val isRequired: Boolean
)
