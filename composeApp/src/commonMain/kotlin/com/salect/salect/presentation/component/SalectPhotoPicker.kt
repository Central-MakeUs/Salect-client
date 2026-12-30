package com.salect.salect.presentation.component

import androidx.compose.runtime.Composable
import com.salect.salect.domain.common.AppResult

/**
 * 플랫폼의 사진 선택 화면을 띄운다. 고른 이미지마다 복사본 경로나 가져오지 못한 이유를 넘긴다.
 * 복사본은 받은 쪽이 다 쓴 뒤 지운다. 아무것도 고르지 않으면 [onDismiss]를 부른다.
 */
@Composable
expect fun SalectPhotoPicker(
    selectionLimit: Int,
    onPick: (List<AppResult<String>>) -> Unit,
    onDismiss: () -> Unit
)
