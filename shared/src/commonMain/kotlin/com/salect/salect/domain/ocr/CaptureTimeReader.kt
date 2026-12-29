package com.salect.salect.domain.ocr

import kotlin.time.Instant

/** 캡처 이미지에 적힌 촬영 시각을 읽는다. 시각이 없거나 읽을 수 없으면 null이고, 지금 시각으로 대신하지 않는다. */
fun interface CaptureTimeReader {
    fun readCapturedAt(imagePath: String): Instant?
}
