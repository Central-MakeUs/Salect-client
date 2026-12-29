package com.salect.salect.presentation.capture

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.model.CaptureReading
import com.salect.salect.domain.ocr.CaptureFileStore
import com.salect.salect.domain.policy.CaptureCountPolicy
import com.salect.salect.domain.usecase.ReadCaptureUseCase
import com.salect.salect.logging.logError
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlin.time.DurationUnit
import kotlin.time.TimeSource

class CaptureViewModel(
    private val readCaptureUseCase: ReadCaptureUseCase,
    private val captureCountPolicy: CaptureCountPolicy,
    private val captureFileStore: CaptureFileStore
) : ViewModel() {
    private val _uiState = MutableStateFlow(CaptureUiState(maxImageCount = captureCountPolicy.maxCount))
    val uiState: StateFlow<CaptureUiState> = _uiState.asStateFlow()

    private val _event = MutableSharedFlow<CaptureEvent>(replay = 0)
    val event: SharedFlow<CaptureEvent> = _event.asSharedFlow()

    private var nextItemId = 0L

    /** 예외 메시지에 캡처에서 읽은 글자가 섞일 수 있어 원인의 종류만 남긴다(11, 15장). */
    private fun toFailure(error: AppError): CaptureItem.Result {
        logError("Capture", "캡처 읽기 실패 ${error.code}: ${error.cause?.let { it::class.simpleName } ?: "-"}")
        return CaptureItem.Result.Failure(error)
    }

    private fun toItemResult(result: AppResult<CaptureReading>): CaptureItem.Result =
        when (result) {
            is AppResult.Success -> CaptureItem.Result.Success(
                products = result.data.products,
                text = result.data.text,
                capturedAt = result.data.capturedAt
            )
            is AppResult.Failure -> toFailure(result.error)
        }

    /** 실패하거나 취소돼도 복사한 캡처는 지운다(7-1장). */
    private suspend fun read(path: String): CaptureItem {
        val startedAt = TimeSource.Monotonic.markNow()

        try {
            val result = toItemResult(readCaptureUseCase(path))

            return CaptureItem(nextItemId++, result, startedAt.elapsedNow().toDouble(DurationUnit.SECONDS))
        } finally {
            captureFileStore.remove(path)
        }
    }

    private suspend fun makeItem(capture: AppResult<String>): CaptureItem =
        when (capture) {
            is AppResult.Success -> read(capture.data)
            is AppResult.Failure -> CaptureItem(nextItemId++, toFailure(capture.error), elapsedSeconds = 0.0)
        }

    private fun removeCopies(captures: List<AppResult<String>>) {
        captures.filterIsInstance<AppResult.Success<String>>().forEach { captureFileStore.remove(it.data) }
    }

    private suspend fun executeRead(captures: List<AppResult<String>>) {
        var failedCount = 0

        try {
            captures.forEach { capture ->
                val item = makeItem(capture)

                _uiState.update { it.copy(items = it.items + item) }
                if (item.result is CaptureItem.Result.Failure) {
                    failedCount += 1
                }
            }
        } finally {
            // 도중에 취소되면 아직 읽지 않은 복사본이 남는다.
            removeCopies(captures)
        }
        _uiState.update { it.copy(isReading = false) }
        if (failedCount > 0) {
            _event.emit(CaptureEvent.ShowReadFailure(failedCount))
        }
    }

    private fun startReading(captures: List<AppResult<String>>) {
        _uiState.update { it.copy(isPickerPresented = false) }
        if (captureCountPolicy.validate(captures.size) is AppResult.Success) {
            _uiState.update { it.copy(items = emptyList(), isReading = true) }
            viewModelScope.launch { executeRead(captures) }
        } else if (captures.isNotEmpty()) {
            removeCopies(captures)
            viewModelScope.launch { _event.emit(CaptureEvent.ShowTooManyImages(captureCountPolicy.maxCount)) }
        }
    }

    fun onAction(action: CaptureAction) {
        when (action) {
            is CaptureAction.ClickPick -> _uiState.update { it.copy(isPickerPresented = true) }
            is CaptureAction.DismissPicker -> _uiState.update { it.copy(isPickerPresented = false) }
            is CaptureAction.PickImages -> startReading(action.captures)
        }
    }
}
