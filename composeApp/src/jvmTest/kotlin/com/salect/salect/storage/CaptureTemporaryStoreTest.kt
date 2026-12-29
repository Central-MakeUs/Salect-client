package com.salect.salect.storage

import com.salect.salect.domain.common.AppResult
import java.io.File
import kotlin.io.path.createTempDirectory
import kotlin.test.AfterTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertTrue

class CaptureTemporaryStoreTest {
    private val root = createTempDirectory().toFile()

    private val source = File(root, "source.png").apply { writeText("capture") }

    private val store = CaptureTemporaryStore(File(root, "copies"))

    private fun copy(): File = File(assertIs<AppResult.Success<String>>(store.copy(source)).data)

    @AfterTest
    fun tearDown() {
        root.deleteRecursively()
    }

    @Test
    fun `복사본만 지우고 원본은 남긴다`() {
        val copied = copy()

        assertEquals("capture", copied.readText())
        store.remove(copied.path)
        assertFalse(copied.exists())
        assertTrue(source.exists())
    }

    @Test
    fun `남은 임시 캡처를 모두 지운다`() {
        val copies = listOf(copy(), copy())

        store.removeAll()
        assertTrue(copies.none { it.exists() })
        assertTrue(source.exists())
    }

    @Test
    fun `복사하지 못하면 실패를 돌려준다`() {
        assertIs<AppResult.Failure>(store.copy(File(root, "없음.png")))
    }
}
