package com.salect.salect.domain.model

/** 가입할 때 보여 줄 약관. 종류와 버전은 서버가 정한 값을 그대로 돌려보낸다. */
data class Terms(
    val type: String,
    val version: String,
    val title: String,
    /** 보여 줄 문서가 없으면 null이다. */
    val url: String?,
    val isRequired: Boolean,
    /** false면 동의를 받지 않고 문서만 보여 준다. */
    val isAgreementNeeded: Boolean
)
