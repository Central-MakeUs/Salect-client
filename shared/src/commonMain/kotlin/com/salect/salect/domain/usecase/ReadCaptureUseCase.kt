package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CaptureArea
import com.salect.salect.domain.model.CaptureReading
import com.salect.salect.domain.model.RecognizedText
import com.salect.salect.domain.ocr.CaptureTextRecognizer
import com.salect.salect.domain.ocr.CaptureTimeReader
import com.salect.salect.domain.policy.CaptureTextPolicy
import com.salect.salect.domain.policy.RereadLinePolicy
import kotlinx.coroutines.CancellationException

class ReadCaptureUseCase(
    private val recognizer: CaptureTextRecognizer,
    private val timeReader: CaptureTimeReader,
    private val captureTextPolicy: CaptureTextPolicy,
    private val rereadLinePolicy: RereadLinePolicy
) {
    private suspend fun reread(imagePath: String, area: CaptureArea): String? =
        when (val result = recognizer.rereadLine(imagePath, area)) {
            is AppResult.Success -> rereadLinePolicy.decide(result.data)
            is AppResult.Failure -> null
        }

    /** 처음에 놓친 상품명 줄만 다시 읽는다. 끝내 못 읽은 줄은 결과에 넣지 않는다. */
    private suspend fun rereadMissedLines(imagePath: String, text: RecognizedText): Map<CaptureArea, String> =
        captureTextPolicy.findMissedLines(text)
            .mapNotNull { area -> reread(imagePath, area)?.let { area to it } }
            .toMap()

    suspend operator fun invoke(imagePath: String): AppResult<CaptureReading> =
        try {
            when (val result = recognizer.recognize(imagePath)) {
                is AppResult.Success -> AppResult.Success(
                    CaptureReading(
                        products = captureTextPolicy.parse(result.data, rereadMissedLines(imagePath, result.data)),
                        text = result.data,
                        capturedAt = timeReader.readCapturedAt(imagePath)
                    )
                )
                is AppResult.Failure -> result
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            AppResult.Failure(AppError.Unknown(e))
        }
}
