package com.salect.salect.domain.policy

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import kotlin.test.Test
import kotlin.test.assertEquals

class CaptureCountPolicyTest {
    private val policy = CaptureCountPolicy()

    @Test
    fun `한 장부터 열 장까지 받는다`() {
        assertEquals(AppResult.Success(1), policy.validate(1))
        assertEquals(AppResult.Success(10), policy.validate(10))
    }

    @Test
    fun `없거나 열 장을 넘으면 받지 않는다`() {
        assertEquals(AppResult.Failure(AppError.ValidationFailed()), policy.validate(0))
        assertEquals(AppResult.Failure(AppError.ValidationFailed()), policy.validate(11))
    }
}
