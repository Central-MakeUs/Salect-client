package com.salect.salect.data.mapper

import com.salect.salect.data.remote.ApiException
import com.salect.salect.domain.common.AppError
import io.ktor.http.HttpStatusCode
import io.ktor.serialization.ContentConvertException
import kotlinx.io.IOException
import kotlinx.serialization.SerializationException

/** 연결 실패와 시간 초과는 [IOException]으로 온다. 서버 오류(5xx)도 다시 시도할 수 있어 같이 묶는다. */
internal fun Exception.toAppError(): AppError =
    when (this) {
        is IOException -> AppError.NetworkError(this)
        is ApiException -> when {
            status == HttpStatusCode.Unauthorized.value -> AppError.Unauthorized(this)
            status == HttpStatusCode.Forbidden.value -> AppError.PermissionDenied(this)
            status == HttpStatusCode.NotFound.value -> AppError.NotFound(this)
            status >= HttpStatusCode.InternalServerError.value -> AppError.NetworkError(this)
            else -> AppError.ValidationFailed(this)
        }
        // 해석 오류의 메시지에는 토큰이 든 응답 일부가 들어 있어, 로그에 남지 않게 종류만 넘긴다(9장).
        is SerializationException, is ContentConvertException ->
            AppError.Unknown(IllegalStateException("응답 해석 실패: ${this::class.simpleName}"))
        else -> AppError.Unknown(this)
    }
