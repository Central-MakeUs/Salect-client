package com.salect.salect.domain.ocr

import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CaptureArea
import com.salect.salect.domain.model.RecognizedText

/** 캡처 이미지의 글자를 기기 안에서 읽는다. 엔진은 플랫폼에서 구현한다. */
interface CaptureTextRecognizer {
    suspend fun recognize(imagePath: String): AppResult<RecognizedText>

    /** [area]에 있는 한 줄을 여러 번 겹쳐 다시 읽는다. 읽힌 만큼 돌려주고, 아무것도 못 읽으면 빈 목록이다. */
    suspend fun rereadLine(imagePath: String, area: CaptureArea): AppResult<List<String>>
}
