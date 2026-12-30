package com.salect.salect.presentation.capture

data class CaptureUiState(
    val items: List<CaptureItem> = emptyList(),
    val maxImageCount: Int,
    val isReading: Boolean = false,
    val isPickerPresented: Boolean = false
)
