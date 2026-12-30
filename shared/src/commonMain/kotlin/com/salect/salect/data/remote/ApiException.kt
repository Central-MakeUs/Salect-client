package com.salect.salect.data.remote

/** 서버가 오류로 답했다. [code]는 서버가 정한 오류 코드(예: A005)이고, 로그에는 이 값과 상태만 남는다. */
internal class ApiException(
    val status: Int,
    val code: String?
) : Exception("HTTP $status ${code ?: "-"}")
