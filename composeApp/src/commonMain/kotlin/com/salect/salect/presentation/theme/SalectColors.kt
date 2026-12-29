package com.salect.salect.presentation.theme

import androidx.compose.ui.graphics.Color

/**
 * 피그마 `SALECT / Color` 변수를 옮긴 용도별 색상 토큰. 이름은 피그마 이름을 camelCase로 바꾼 것이다.
 * 다크 모드는 미정이라 라이트 값만 있다. 이름과 값은 iOS의 `SalectColors.swift`와 1:1로 맞춘다.
 */
object SalectColors {
    /** 피그마 `SALECT / Primitives`. 화면에서 직접 쓰지 않도록 이 파일 안에서만 쓴다. */
    private object Primitive {
        val ink = Color(0xFF191919)

        val inkPressed = Color(0xFF2C2C2A)

        val inkOverlay40 = Color(0xFF191919).copy(alpha = 0.4f)

        val white = Color(0xFFFFFFFF)

        val lime = Color(0xFFD4E85A)

        val limeEdge = Color(0xFF78892C)

        val warm50 = Color(0xFFF6F6F2)

        val warm200 = Color(0xFFE5E5DE)

        val gray50 = Color(0xFFF7F7F4)

        val grayBorder = Color(0xFFEAEAE5)

        val gray300 = Color(0xFFB4B6AC)

        val gray400 = Color(0xFF8A8B84)

        val grayDisabled = Color(0xFFA3A49D)

        val muted = Color(0xFF62645D)

        val redDanger = Color(0xFFB43522)

        val kakaoYellow = Color(0xFFFEE500)
    }

    // text

    val textPrimary = Primitive.ink

    val textInverse = Primitive.white

    val textSecondary = Primitive.muted

    val textPlaceholder = Primitive.muted

    val textDisabled = Primitive.grayDisabled

    // icon

    val iconPrimary = Primitive.ink

    val iconInverse = Primitive.white

    val iconSecondary = Primitive.muted

    val iconPlaceholder = Primitive.muted

    // bg

    val bgDefault = Primitive.white

    val bgInverse = Primitive.ink

    val bgSubtle = Primitive.gray50

    val bgActionPressed = Primitive.inkPressed

    val bgActionDisabled = Primitive.gray50

    // border

    val borderStrong = Primitive.ink

    val borderInputFocus = Primitive.ink

    val borderDefault = Primitive.grayBorder

    val borderBudgetTrack = Primitive.warm200

    val borderInputError = Primitive.redDanger

    // surface

    val surfaceSheet = Primitive.white

    val surfacePriceSummary = Primitive.warm50

    val surfaceImagePlaceholder = Primitive.warm50

    val surfaceOverlay = Primitive.inkOverlay40

    // status

    val statusPositiveMarker = Primitive.lime

    val statusPositiveText = Primitive.ink

    val statusPositiveMarkerEdge = Primitive.limeEdge

    val statusNeutralMarker = Primitive.gray300

    val statusNeutralText = Primitive.muted

    val statusUnknownMarker = Primitive.gray400

    val statusDangerMarker = Primitive.redDanger

    val statusDangerText = Primitive.redDanger

    // accent

    val accentLime = Primitive.lime

    // signal

    val signalBudgetUsed = Primitive.ink

    // provider

    val providerKakaoBg = Primitive.kakaoYellow

    // skeleton

    val skeletonBase = Primitive.grayBorder

    val skeletonHighlight = Primitive.gray50
}
