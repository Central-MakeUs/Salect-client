package com.salect.salect.domain.model

/** 캡처에서 다시 읽을 부분. 좌표는 [RecognizedLine]과 같은 픽셀 값이다. */
data class CaptureArea(
    val left: Int,
    val top: Int,
    val right: Int,
    val bottom: Int
)
