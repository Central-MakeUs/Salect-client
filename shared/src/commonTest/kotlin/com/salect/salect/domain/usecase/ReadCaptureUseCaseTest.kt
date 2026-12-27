package com.salect.salect.domain.usecase

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.RecognizedLine
import com.salect.salect.domain.model.RecognizedText
import com.salect.salect.domain.ocr.CaptureTextRecognizer
import com.salect.salect.domain.policy.CaptureTextPolicy
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertIs

class ReadCaptureUseCaseTest {
    private fun useCase(recognize: () -> AppResult<RecognizedText>) = ReadCaptureUseCase(
        recognizer = object : CaptureTextRecognizer {
            override suspend fun recognize(imagePath: String) = recognize()
        },
        captureTextPolicy = CaptureTextPolicy()
    )

    @Test
    fun `읽은 글자를 해석해 돌려준다`() = runTest {
        val text = RecognizedText(listOf(RecognizedLine("41,930원", 0, 0, 100, 40)), imageWidth = 1179)
        val result = useCase { AppResult.Success(text) }("capture.png")

        assertIs<AppResult.Success<*>>(result)
        assertEquals(41_930, (result as AppResult.Success).data.products.single().salePrice)
        assertEquals(text, result.data.text)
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
