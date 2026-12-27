package com.salect.salect.domain.ocr

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.RecognizedLine

/** 캡처 이미지의 글자를 기기 안에서 읽는다. 엔진은 플랫폼에서 구현한다. */
interface CaptureTextRecognizer {
    suspend fun recognize(imagePath: String): AppResult<List<RecognizedLine>>
}
