package com.salect.salect.di

import com.salect.salect.domain.ocr.CaptureFileStore
import com.salect.salect.domain.ocr.CaptureTextRecognizer
import com.salect.salect.domain.ocr.CaptureTimeReader
import com.salect.salect.domain.policy.CaptureCountPolicy
import com.salect.salect.domain.policy.CaptureTextPolicy
import com.salect.salect.domain.policy.RereadLinePolicy
import com.salect.salect.domain.usecase.ReadCaptureUseCase
import com.salect.salect.presentation.capture.CaptureViewModel

/** 플랫폼 구현을 받아 화면에 필요한 의존성을 조립한다. */
class AppContainer(
    private val captureTextRecognizer: CaptureTextRecognizer,
    private val captureTimeReader: CaptureTimeReader,
    private val captureFileStore: CaptureFileStore
) {
    fun createCaptureViewModel(): CaptureViewModel =
        CaptureViewModel(
            readCaptureUseCase = ReadCaptureUseCase(
                recognizer = captureTextRecognizer,
                timeReader = captureTimeReader,
                captureTextPolicy = CaptureTextPolicy(),
                rereadLinePolicy = RereadLinePolicy()
            ),
            captureCountPolicy = CaptureCountPolicy(),
            captureFileStore = captureFileStore
        )
}
