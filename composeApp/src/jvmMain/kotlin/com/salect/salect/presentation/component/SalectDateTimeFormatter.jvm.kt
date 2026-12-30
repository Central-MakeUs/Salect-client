package com.salect.salect.presentation.component

import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

// SimpleDateFormat은 스레드에 안전하지 않아 매번 만든다.
internal actual fun formatDateTime(epochMilliseconds: Long): String =
    SimpleDateFormat("yyyy. M. d. a h:mm:ss", Locale.KOREA).format(Date(epochMilliseconds))
