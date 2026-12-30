package com.salect.salect.ocr

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import androidx.exifinterface.media.ExifInterface
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions
import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CaptureArea
import com.salect.salect.domain.model.RecognizedLine
import com.salect.salect.domain.model.RecognizedText
import com.salect.salect.domain.ocr.CaptureTextRecognizer
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.withContext
import kotlin.math.roundToInt

/** 캡처의 글자를 ML Kit으로 기기 안에서 읽는다. 이미지와 글자는 기기 밖으로 보내지 않는다. */
class OcrCaptureTextRecognizer : CaptureTextRecognizer {
    // 초기화에 실패하면 앱이 죽지 않고 읽기 실패로 처리되도록 처음 읽을 때 만든다(7-1장).
    private val recognizer by lazy { TextRecognition.getClient(KoreanTextRecognizerOptions.Builder().build()) }

    /** EXIF에 적힌 방향대로 세운 이미지. 파일이 없거나 이미지가 아니면 null이다. */
    private fun decodeUpright(imagePath: String): Bitmap? =
        BitmapFactory.decodeFile(imagePath)?.let { bitmap ->
            val rotation = ExifInterface(imagePath).rotationDegrees

            if (rotation == 0) {
                bitmap
            } else {
                val matrix = Matrix().apply { postRotate(rotation.toFloat()) }

                Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
            }
        }

    /** [area]의 한 줄을 늘려서 [REREAD_COUNT]번 쌓는다. */
    private fun repeatedLine(image: Bitmap, area: CaptureArea): Bitmap {
        val width = ((area.right - area.left) * REREAD_SCALE_X).roundToInt()
        val lineHeight = ((area.bottom - area.top) * REREAD_SCALE_Y).roundToInt()
        val result = Bitmap.createBitmap(width, lineHeight * REREAD_COUNT, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(result)
        val paint = Paint(Paint.FILTER_BITMAP_FLAG)

        canvas.drawColor(Color.BLACK)
        repeat(REREAD_COUNT) { index ->
            canvas.save()
            canvas.translate(0f, (lineHeight * index).toFloat())
            canvas.clipRect(0, 0, width, lineHeight)
            canvas.scale(REREAD_SCALE_X, REREAD_SCALE_Y)
            canvas.drawBitmap(image, -area.left.toFloat(), -area.top.toFloat(), paint)
            canvas.restore()
        }
        return result
    }

    private fun toRecognizedLines(text: Text): List<RecognizedLine> =
        text.textBlocks.flatMap { it.lines }.mapNotNull { line ->
            line.boundingBox?.let { RecognizedLine(line.text, it.left, it.top, it.right, it.bottom) }
        }

    private suspend fun <T> readImage(imagePath: String, read: suspend (Bitmap) -> T): AppResult<T> =
        withContext(Dispatchers.Default) {
            try {
                decodeUpright(imagePath)?.let { AppResult.Success(read(it)) }
                    ?: AppResult.Failure(AppError.NotFound())
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                AppResult.Failure(AppError.Unknown(e))
            }
        }

    override suspend fun recognize(imagePath: String): AppResult<RecognizedText> =
        readImage(imagePath) { image ->
            val text = recognizer.process(InputImage.fromBitmap(image, 0)).await()

            RecognizedText(lines = toRecognizedLines(text), imageWidth = image.width)
        }

    override suspend fun rereadLine(imagePath: String, area: CaptureArea): AppResult<List<String>> =
        readImage(imagePath) { image ->
            val text = recognizer.process(InputImage.fromBitmap(repeatedLine(image, area), 0)).await()

            text.textBlocks.flatMap { it.lines }.map { it.text }
        }

    /**
     * ML Kit은 "HM00509KT1016"처럼 영문과 숫자가 섞인 줄을 자주 놓친다.
     * 같은 줄을 네 번 쌓고 가로로 늘리면 읽힌다. iOS 실기기에서 비교해 정한 값을 그대로 쓴다.
     */
    private companion object {
        const val REREAD_COUNT = 4

        const val REREAD_SCALE_X = 2.25f

        const val REREAD_SCALE_Y = 1.5f
    }
}
