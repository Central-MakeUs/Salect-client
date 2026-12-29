package com.salect.salect.presentation.capture

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CaptureArea
import com.salect.salect.domain.model.RecognizedText
import com.salect.salect.domain.ocr.CaptureTextRecognizer
import kotlinx.coroutines.delay

/** 정해 둔 결과를 부를 때마다 차례로 돌려준다. */
class FakeCaptureTextRecognizer(results: List<AppResult<RecognizedText>>) : CaptureTextRecognizer {
    private val remaining = results.toMutableList()

    override suspend fun recognize(imagePath: String): AppResult<RecognizedText> {
        delay(1)
        return remaining.removeAt(0)
    }

    override suspend fun rereadLine(imagePath: String, area: CaptureArea): AppResult<List<String>> =
        AppResult.Success(emptyList())
}
