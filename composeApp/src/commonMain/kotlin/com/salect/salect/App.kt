package com.salect.salect

import androidx.compose.runtime.Composable
import androidx.lifecycle.viewmodel.compose.viewModel
import com.salect.salect.di.AppContainer
import com.salect.salect.presentation.capture.CaptureScreen
import com.salect.salect.presentation.theme.SalectTheme

@Composable
fun App(appContainer: AppContainer) {
    SalectTheme {
        CaptureScreen(viewModel = viewModel { appContainer.createCaptureViewModel() })
    }
}
