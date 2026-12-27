package com.salect.salect.domain.common

sealed interface AppError {
    val code: String

    val cause: Throwable?

    data class Unauthorized(override val cause: Throwable? = null) : AppError {
        override val code: String = "UNAUTHORIZED"
    }

    data class PermissionDenied(override val cause: Throwable? = null) : AppError {
        override val code: String = "PERMISSION_DENIED"
    }

    data class ValidationFailed(override val cause: Throwable? = null) : AppError {
        override val code: String = "VALIDATION_FAILED"
    }

    data class NetworkError(override val cause: Throwable? = null) : AppError {
        override val code: String = "NETWORK_ERROR"
    }

    data class NotFound(override val cause: Throwable? = null) : AppError {
        override val code: String = "NOT_FOUND"
    }

    data class Unknown(override val cause: Throwable? = null) : AppError {
        override val code: String = "UNKNOWN"
    }
}
