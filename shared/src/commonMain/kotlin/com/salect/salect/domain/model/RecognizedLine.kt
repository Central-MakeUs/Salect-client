package com.salect.salect.domain.model

/** OCR이 읽은 한 줄. 좌표는 이미지 왼쪽 위를 원점으로 하는 픽셀 값이다. */
data class RecognizedLine(
    val text: String,
    val left: Int,
    val top: Int,
    val right: Int,
    val bottom: Int
)
