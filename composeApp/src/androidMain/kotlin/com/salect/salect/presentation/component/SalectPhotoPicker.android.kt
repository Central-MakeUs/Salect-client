package com.salect.salect.presentation.component

import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts.PickMultipleVisualMedia
import androidx.activity.result.contract.ActivityResultContracts.PickVisualMedia
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalContext
import com.salect.salect.domain.common.AppResult
import com.salect.salect.storage.CaptureTemporaryStore
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.withContext

/** 도중에 취소되면 이미 만든 복사본을 지운다. */
private suspend fun copyAll(store: CaptureTemporaryStore, uris: List<Uri>): List<AppResult<String>> {
    val captures = mutableListOf<AppResult<String>>()

    try {
        withContext(Dispatchers.IO) {
            uris.forEach { uri ->
                ensureActive()
                captures += store.copy(uri)
            }
        }
    } catch (e: CancellationException) {
        captures.filterIsInstance<AppResult.Success<String>>().forEach { store.remove(it.data) }
        throw e
    }
    return captures
}

/**
 * 시스템 사진 선택기. 사진첩 권한이 필요 없다.
 *
 * 화면을 돌려 Activity가 다시 만들어져도 선택기를 두 번 띄우거나 고른 사진을 잃지 않도록 진행 상태를 저장한다.
 * 사진 선택기가 없는 기기에서는 문서 선택기로 바뀌어 [selectionLimit]을 넘겨 고를 수 있다.
 */
@Composable
actual fun SalectPhotoPicker(
    selectionLimit: Int,
    onPick: (List<AppResult<String>>) -> Unit,
    onDismiss: () -> Unit
) {
    val context = LocalContext.current
    val store = remember(context) { CaptureTemporaryStore(context) }
    val currentOnPick by rememberUpdatedState(onPick)
    val currentOnDismiss by rememberUpdatedState(onDismiss)
    var isLaunched by rememberSaveable { mutableStateOf(false) }
    var pickedUris by rememberSaveable { mutableStateOf<ArrayList<Uri>?>(null) }
    val launcher = rememberLauncherForActivityResult(PickMultipleVisualMedia(selectionLimit)) { uris ->
        if (uris.isEmpty()) currentOnDismiss() else pickedUris = ArrayList(uris)
    }

    LaunchedEffect(Unit) {
        if (!isLaunched) {
            isLaunched = true
            launcher.launch(PickVisualMediaRequest(PickVisualMedia.ImageOnly))
        }
    }
    LaunchedEffect(pickedUris) {
        pickedUris?.let { currentOnPick(copyAll(store, it)) }
    }
}
