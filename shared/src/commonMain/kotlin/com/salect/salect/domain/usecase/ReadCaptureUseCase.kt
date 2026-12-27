package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CaptureReading
import com.salect.salect.domain.ocr.CaptureTextRecognizer
import com.salect.salect.domain.policy.CaptureTextPolicy
import kotlinx.coroutines.CancellationException

class ReadCaptureUseCase(
    private val recognizer: CaptureTextRecognizer,
    private val captureTextPolicy: CaptureTextPolicy
) {
    suspend operator fun invoke(imagePath: String): AppResult<CaptureReading> =
        try {
            when (val result = recognizer.recognize(imagePath)) {
                is AppResult.Success -> AppResult.Success(
                    CaptureReading(products = captureTextPolicy.parse(result.data), text = result.data)
                )
                is AppResult.Failure -> result
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            AppResult.Failure(AppError.Unknown(e))
        }
}
