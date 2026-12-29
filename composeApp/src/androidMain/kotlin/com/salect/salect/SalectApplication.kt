package com.salect.salect

import android.app.Application
import com.salect.salect.di.AppContainer
import com.salect.salect.ocr.OcrCaptureTextRecognizer
import com.salect.salect.storage.CaptureTemporaryStore
import com.salect.salect.storage.ExifCaptureTimeReader

class SalectApplication : Application() {
    val appContainer: AppContainer by lazy {
        AppContainer(
            captureTextRecognizer = OcrCaptureTextRecognizer(),
            captureTimeReader = ExifCaptureTimeReader(),
            captureFileStore = CaptureTemporaryStore(this)
        )
    }

    // Activity는 화면을 돌릴 때마다 다시 만들어져 읽는 중인 복사본까지 지울 수 있으므로 여기서 지운다.
    override fun onCreate() {
        super.onCreate()
        CaptureTemporaryStore(this).removeAll()
    }
}
