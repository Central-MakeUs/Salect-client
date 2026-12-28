package com.salect.salect.domain.model

import kotlin.time.Instant

/** 캡처 한 장을 읽은 결과. [text]는 인식 결과를 눈으로 확인할 때 쓴다. */
data class CaptureReading(
    val products: List<CapturedProduct>,
    val text: RecognizedText,
    /** 캡처한 시각. [products]에 모두 똑같이 적용한다. 모르면 null이고, 서버는 공용 가격 기록에서 뺀다. */
    val capturedAt: Instant?
)
