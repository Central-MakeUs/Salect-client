package com.salect.salect.presentation.capture

sealed interface CaptureEvent {
    /** 고른 캡처 중 일부나 전부를 읽지 못했다. */
    data class ShowReadFailure(val count: Int) : CaptureEvent

    /** 한 번에 받을 수 있는 장수를 넘겼다. */
    data class ShowTooManyImages(val limit: Int) : CaptureEvent
}
