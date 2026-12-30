package com.salect.salect.data.remote

import kotlinx.serialization.Serializable

/** 서버 오류 응답(ProblemDetail)에서 앱이 쓰는 부분. */
@Serializable
internal data class ErrorDto(val code: String? = null)
