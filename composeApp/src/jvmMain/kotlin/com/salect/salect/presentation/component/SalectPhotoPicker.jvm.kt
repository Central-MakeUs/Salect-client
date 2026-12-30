package com.salect.salect.presentation.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import com.salect.salect.domain.common.AppResult
import com.salect.salect.storage.CaptureTemporaryStore
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.awt.FileDialog
import java.awt.Frame

/** 파일 선택 창. 고를 수 있는 장수를 막지 못하므로 [selectionLimit]을 넘겨 고를 수 있다. */
@Composable
actual fun SalectPhotoPicker(
    selectionLimit: Int,
    onPick: (List<AppResult<String>>) -> Unit,
    onDismiss: () -> Unit
) {
    val store = remember { CaptureTemporaryStore() }
    val currentOnPick by rememberUpdatedState(onPick)
    val currentOnDismiss by rememberUpdatedState(onDismiss)

    LaunchedEffect(Unit) {
        val captures = withContext(Dispatchers.IO) {
            val dialog = FileDialog(null as Frame?)

            dialog.isMultipleMode = true
            dialog.isVisible = true
            dialog.files.map(store::copy)
        }

        if (captures.isEmpty()) currentOnDismiss() else currentOnPick(captures)
    }
}
