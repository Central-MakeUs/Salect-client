package com.salect.salect.domain.common

import kotlin.test.Test
import kotlin.test.assertEquals

class AppErrorTest {
    @Test
    fun `네트워크와 알 수 없는 오류만 다시 시도할 수 있다`() {
        val errors = listOf(
            AppError.Unauthorized(), AppError.PermissionDenied(), AppError.ValidationFailed(),
            AppError.NetworkError(), AppError.NotFound(), AppError.Unknown()
        )

        assertEquals(listOf("NETWORK_ERROR", "UNKNOWN"), errors.filter { it.isRetryable }.map { it.code })
    }
}
