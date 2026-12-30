package com.salect.salect.presentation.capture

import com.salect.salect.domain.common.AppResult

sealed interface CaptureAction {
    data object ClickPick : CaptureAction

    data object DismissPicker : CaptureAction

    /** 고른 캡처마다 복사본 경로나, 사진첩에서 가져오지 못한 이유를 담는다. */
    data class PickImages(val captures: List<AppResult<String>>) : CaptureAction
}
