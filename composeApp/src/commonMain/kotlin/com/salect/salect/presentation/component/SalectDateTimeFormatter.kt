package com.salect.salect.presentation.component

import kotlin.time.Instant

/** 날짜와 시각 표시 형식. 기기의 시간대로 보여 준다. */
object SalectDateTimeFormatter {
    fun dateTime(instant: Instant): String = formatDateTime(instant.toEpochMilliseconds())
}

/** "2026. 12. 28. 오후 12:36:00"처럼 기기의 시간대로 바꾼다. */
internal expect fun formatDateTime(epochMilliseconds: Long): String
