package com.salect.salect.domain.policy

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult

/** 한 번에 담을 수 있는 캡처 장수를 정한다 (7-1장). */
class CaptureCountPolicy {
    val maxCount: Int = 10

    fun validate(count: Int): AppResult<Int> =
        if (count in 1..maxCount) AppResult.Success(count) else AppResult.Failure(AppError.ValidationFailed())
}
