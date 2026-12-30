package com.salect.salect.storage

import androidx.exifinterface.media.ExifInterface
import com.salect.salect.domain.ocr.CaptureTimeReader
import java.io.IOException
import java.text.ParsePosition
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone
import kotlin.time.Instant

/**
 * 캡처 파일의 EXIF에서 촬영 시각을 읽는다. 기기에 따라 스크린샷에 시각을 적지 않으면 null이다.
 *
 * 시간대가 적혀 있으면 그대로 쓰고, 없으면 지금 기기의 시간대에서 찍었다고 본다.
 * 캡처한 뒤 시간대가 다른 곳으로 옮겼으면 그만큼 어긋난다.
 */
class ExifCaptureTimeReader(
    private val timeZone: () -> TimeZone = TimeZone::getDefault
) : CaptureTimeReader {
    private fun parse(text: String, pattern: String): Instant? {
        val format = SimpleDateFormat(pattern, Locale.US)

        format.timeZone = timeZone()
        format.isLenient = false
        return format.parse(text, ParsePosition(0))?.let { Instant.fromEpochMilliseconds(it.time) }
    }

    internal fun toInstant(dateTime: String, offset: String?): Instant? =
        offset?.let { parse(dateTime + it, "yyyy:MM:dd HH:mm:ssXXX") } ?: parse(dateTime, "yyyy:MM:dd HH:mm:ss")

    override fun readCapturedAt(imagePath: String): Instant? =
        try {
            val exif = ExifInterface(imagePath)

            exif.getAttribute(ExifInterface.TAG_DATETIME_ORIGINAL)
                ?.let { toInstant(it, exif.getAttribute(ExifInterface.TAG_OFFSET_TIME_ORIGINAL)) }
        } catch (_: IOException) {
            null
        }
}
