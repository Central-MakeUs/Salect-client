package com.salect.salect.presentation.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable

/** 다크 모드는 미정이라 시스템 설정과 상관없이 라이트 색상만 쓴다. */
private val LightColors = lightColorScheme(
    primary = SalectColors.bgInverse,
    onPrimary = SalectColors.textInverse,
    background = SalectColors.bgDefault,
    onBackground = SalectColors.textPrimary,
    surface = SalectColors.surfaceSheet,
    onSurface = SalectColors.textPrimary,
    onSurfaceVariant = SalectColors.textSecondary,
    surfaceContainerHigh = SalectColors.surfaceSheet,
    outlineVariant = SalectColors.borderDefault,
    error = SalectColors.statusDangerText
)

@Composable
fun SalectTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = LightColors, content = content)
}
