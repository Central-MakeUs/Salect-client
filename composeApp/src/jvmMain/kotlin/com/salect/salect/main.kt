package com.salect.salect

import androidx.compose.ui.window.Window
import androidx.compose.ui.window.application
import com.salect.salect.di.AppContainer
import com.salect.salect.ocr.FakeOcrCaptureTextRecognizer
import com.salect.salect.storage.CaptureTemporaryStore

fun main() {
    val captureFileStore = CaptureTemporaryStore()
    val appContainer = AppContainer(
        captureTextRecognizer = FakeOcrCaptureTextRecognizer(),
        // Fake OCR은 고른 파일을 읽지 않으므로 캡처한 시각도 모르는 것으로 둔다.
        captureTimeReader = { null },
        captureFileStore = captureFileStore
    )

    captureFileStore.removeAll()
    application {
        Window(
            onCloseRequest = ::exitApplication,
            title = "Salect",
        ) {
            App(appContainer)
        }
    }
}
