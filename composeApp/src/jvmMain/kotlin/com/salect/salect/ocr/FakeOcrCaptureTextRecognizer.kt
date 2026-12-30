package com.salect.salect.ocr

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CaptureArea
import com.salect.salect.domain.model.RecognizedLine
import com.salect.salect.domain.model.RecognizedText
import com.salect.salect.domain.ocr.CaptureTextRecognizer

/**
 * Desktop에서 화면을 확인할 때 쓰는 Fake OCR(7-1장). 샘플은 iOS 시뮬레이터의 Fake와 같다.
 * 환경 변수 `FAKE_OCR_CASE`로 경우를 고르고, 없으면 부를 때마다 차례로 바꾼다.
 */
class FakeOcrCaptureTextRecognizer(
    private val fixedCase: String? = System.getenv("FAKE_OCR_CASE")
) : CaptureTextRecognizer {
    private enum class Sample(val caseName: String) {
        DETAIL("detail"),
        LIKED_LIST("likedList"),
        MISSING_NAME("missingName"),
        MISSING_PRICE("missingPrice"),
        FAILURE("failure")
    }

    private var nextIndex = 0

    private fun nextSample(): Sample {
        val sample = Sample.entries[nextIndex % Sample.entries.size]

        nextIndex += 1
        return Sample.entries.find { it.caseName == fixedCase } ?: sample
    }

    private fun line(text: String, top: Int): RecognizedLine =
        RecognizedLine(text = text, left = 40, top = top, right = 900, bottom = top + 44)

    private fun likedCell(left: Int, number: Int): List<RecognizedLine> =
        listOf("샘플 브랜드" to 1439, "샘플 셔츠 $number" to 1498, "30% 4$number,900원" to 1560).map { (text, top) ->
            RecognizedLine(text = text, left = left, top = top, right = left + 280, bottom = top + 34)
        }

    private fun lines(sample: Sample): List<RecognizedLine> {
        val title = listOf(line("샘플 브랜드 >", top = 1400), line("샘플 코튼 셔츠", top = 1460))
        val header = listOf(line("좋아요 최근 본", top = 230))
        val price = listOf(line("59,900원", top = 1530), line("30% 41,930원", top = 1590))

        return when (sample) {
            Sample.DETAIL -> title + price
            Sample.LIKED_LIST -> header + (0 until 3).flatMap { likedCell(left = it * 393 + 36, number = it + 1) }
            Sample.MISSING_NAME -> price
            Sample.MISSING_PRICE -> title
            Sample.FAILURE -> emptyList()
        }
    }

    override suspend fun recognize(imagePath: String): AppResult<RecognizedText> {
        val sample = nextSample()

        return if (sample == Sample.FAILURE) {
            AppResult.Failure(AppError.Unknown())
        } else {
            AppResult.Success(RecognizedText(lines = lines(sample), imageWidth = 1179))
        }
    }

    override suspend fun rereadLine(imagePath: String, area: CaptureArea): AppResult<List<String>> =
        AppResult.Success(emptyList())
}
