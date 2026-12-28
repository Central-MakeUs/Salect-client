package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CaptureArea
import com.salect.salect.domain.model.CaptureReading
import com.salect.salect.domain.model.RecognizedLine
import com.salect.salect.domain.model.RecognizedText
import com.salect.salect.domain.ocr.CaptureTextRecognizer
import com.salect.salect.domain.policy.CaptureTextPolicy
import com.salect.salect.domain.policy.EllipsisLikedListCaptures
import com.salect.salect.domain.policy.RereadLinePolicy
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertIs
import kotlin.test.assertNull
import kotlin.time.Instant

class ReadCaptureUseCaseTest {
    private val rereadAreas = mutableListOf<CaptureArea>()

    private fun useCase(
        reread: AppResult<List<String>> = AppResult.Success(emptyList()),
        capturedAt: Instant? = null,
        recognize: () -> AppResult<RecognizedText>
    ) = ReadCaptureUseCase(
        recognizer = object : CaptureTextRecognizer {
            override suspend fun recognize(imagePath: String) = recognize()

            override suspend fun rereadLine(imagePath: String, area: CaptureArea): AppResult<List<String>> {
                rereadAreas.add(area)
                return reread
            }
        },
        timeReader = { capturedAt },
        captureTextPolicy = CaptureTextPolicy(),
        rereadLinePolicy = RereadLinePolicy()
    )

    private suspend fun missedName(reread: AppResult<List<String>>): Pair<String?, Boolean> {
        val result = useCase(reread) { AppResult.Success(EllipsisLikedListCaptures.withMissedLine) }("capture.png")

        return assertIs<AppResult.Success<CaptureReading>>(result).data.products.single { it.brand == "메종 키츠네" }
            .let { it.name to it.isInputRequired }
    }

    @Test
    fun `읽은 글자를 해석해 돌려준다`() = runTest {
        val text = RecognizedText(listOf(RecognizedLine("41,930원", 0, 0, 100, 40)), imageWidth = 1179)
        val result = useCase { AppResult.Success(text) }("capture.png")

        assertIs<AppResult.Success<*>>(result)
        assertEquals(41_930, (result as AppResult.Success).data.products.single().salePrice)
        assertEquals(text, result.data.text)
    }

    @Test
    fun `캡처한 시각을 함께 돌려주고 모르면 비운다`() = runTest {
        val capturedAt = Instant.parse("2026-12-28T03:36:00Z")
        val text = RecognizedText(emptyList(), imageWidth = 1179)
        val known = useCase(capturedAt = capturedAt) { AppResult.Success(text) }("capture.png")
        val unknown = useCase { AppResult.Success(text) }("capture.png")

        assertEquals(capturedAt, assertIs<AppResult.Success<CaptureReading>>(known).data.capturedAt)
        assertNull(assertIs<AppResult.Success<CaptureReading>>(unknown).data.capturedAt)
    }

    @Test
    fun `놓친 상품명 줄만 다시 읽어 잇는다`() = runTest {
        val reread = AppResult.Success(listOf("츠 IU00355KM000..", "츠 IU00355KM000...", "* IU00355KM000..."))

        assertEquals("칠랙스 폭스 후드 티셔츠 IU00355KM000..." to false, missedName(reread))
        assertEquals(listOf(CaptureArea(left = 800, top = 2038, right = 1179, bottom = 2116)), rereadAreas)
    }

    @Test
    fun `글자를 못 믿으면 앞줄까지만 남기고 줄임표를 붙여 입력을 받는다`() = runTest {
        val reread = AppResult.Success(listOf("* IUO0355KM000.", "* |U00355KM000..."))

        assertEquals("칠랙스 폭스 후드 티셔..." to true, missedName(reread))
    }

    @Test
    fun `다시 읽지 못해도 앞줄까지만 남기고 줄임표를 붙여 입력을 받는다`() = runTest {
        val expected = "칠랙스 폭스 후드 티셔..." to true

        assertEquals(expected, missedName(AppResult.Success(emptyList())))
        assertEquals(expected, missedName(AppResult.Failure(AppError.Unknown())))
    }

    @Test
    fun `인식 실패는 그대로 전달한다`() = runTest {
        val failure = AppResult.Failure(AppError.NotFound())

        assertEquals(failure, useCase { failure }("capture.png"))
    }

    @Test
    fun `예외는 AppError로 바꾼다`() = runTest {
        val result = useCase { throw IllegalStateException() }("capture.png")

        assertIs<AppError.Unknown>(assertIs<AppResult.Failure>(result).error)
    }

    @Test
    fun `취소는 삼키지 않는다`() = runTest {
        assertFailsWith<CancellationException> {
            useCase { throw CancellationException("취소") }("capture.png")
        }
    }
}
