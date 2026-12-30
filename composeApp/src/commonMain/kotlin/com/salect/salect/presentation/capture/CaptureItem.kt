package com.salect.salect.presentation.capture

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.model.CapturedProduct
import com.salect.salect.domain.model.RecognizedText
import kotlin.time.Instant

data class CaptureItem(
    val id: Long,
    val result: Result,
    val elapsedSeconds: Double
) {
    sealed interface Result {
        data class Success(
            val products: List<CapturedProduct>,
            val text: RecognizedText,
            val capturedAt: Instant?
        ) : Result

        data class Failure(val error: AppError) : Result
    }
}
