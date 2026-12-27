package com.salect.salect.domain.model

/** 캡처 한 장을 읽은 결과. [lines]는 인식 결과를 눈으로 확인할 때 쓴다. */
data class CaptureReading(
    val product: CapturedProduct,
    val lines: List<RecognizedLine>
)
