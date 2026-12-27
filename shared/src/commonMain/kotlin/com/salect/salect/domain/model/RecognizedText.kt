package com.salect.salect.domain.model

/** 캡처 한 장에서 OCR이 읽은 글자. [imageWidth]는 화면 배치를 비율로 따질 때 쓴다. */
data class RecognizedText(
    val lines: List<RecognizedLine>,
    val imageWidth: Int
)
