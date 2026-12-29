package com.salect.salect.storage

import java.util.TimeZone
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class ExifCaptureTimeReaderTest {
    private val reader = ExifCaptureTimeReader { TimeZone.getTimeZone("Asia/Seoul") }

    @Test
    fun `시간대가 없으면 기기의 시간대로 본다`() {
        assertEquals("2026-12-27T23:36:05Z", reader.toInstant("2026:12:28 08:36:05", null).toString())
    }

    @Test
    fun `시간대가 적혀 있으면 그대로 쓴다`() {
        assertEquals("2026-12-28T13:36:05Z", reader.toInstant("2026:12:28 08:36:05", "-05:00").toString())
    }

    @Test
    fun `시간대가 잘못 적혀 있으면 기기의 시간대로 본다`() {
        assertEquals("2026-12-27T23:36:05Z", reader.toInstant("2026:12:28 08:36:05", "?").toString())
    }

    @Test
    fun `시각이 잘못되면 비운다`() {
        assertNull(reader.toInstant("0000:00:00 00:00:00", null))
        assertNull(reader.toInstant("", null))
    }
}
