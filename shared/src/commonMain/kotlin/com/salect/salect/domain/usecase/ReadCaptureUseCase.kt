package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CaptureArea
import com.salect.salect.domain.model.CaptureReading
import com.salect.salect.domain.model.RecognizedText
import com.salect.salect.domain.model.RereadLine
import com.salect.salect.domain.ocr.CaptureTextRecognizer
import com.salect.salect.domain.policy.CaptureTextPolicy
import com.salect.salect.domain.policy.RereadLinePolicy
import kotlinx.coroutines.CancellationException

class ReadCaptureUseCase(
    private val recognizer: CaptureTextRecognizer,
    private val captureTextPolicy: CaptureTextPolicy,
    private val rereadLinePolicy: RereadLinePolicy
) {
    private suspend fun reread(imagePath: String, area: CaptureArea): RereadLine =
        when (val result = recognizer.rereadLine(imagePath, area)) {
            is AppResult.Success -> rereadLinePolicy.decide(result.data)
            is AppResult.Failure -> RereadLine(text = null, isShortened = false)
        }

    /**
     * 처음에 놓친 상품명 줄만 다시 읽는다. 글자를 못 믿으면 줄 끝만 한 번 더 읽어 "..."이 있는지 확인한다.
     * 다시 읽기에 실패하면 처음 읽은 결과를 그대로 쓴다.
     */
    private suspend fun rereadMissedLines(imagePath: String, text: RecognizedText): Map<CaptureArea, RereadLine> =
        captureTextPolicy.findMissedLines(text).associateWith { area ->
            val line = reread(imagePath, area)

            if (line.text == null && !line.isShortened) {
                line.copy(isShortened = reread(imagePath, rereadLinePolicy.tailOf(area)).isShortened)
            } else {
                line
            }
        }

    suspend operator fun invoke(imagePath: String): AppResult<CaptureReading> =
        try {
            when (val result = recognizer.recognize(imagePath)) {
                is AppResult.Success -> AppResult.Success(
                    CaptureReading(
                        products = captureTextPolicy.parse(result.data, rereadMissedLines(imagePath, result.data)),
                        text = result.data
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
