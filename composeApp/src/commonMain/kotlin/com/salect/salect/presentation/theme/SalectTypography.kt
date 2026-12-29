package com.salect.salect.presentation.theme

import androidx.compose.runtime.Composable
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.LineHeightStyle
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp
import org.jetbrains.compose.resources.Font
import salect.composeapp.generated.resources.Res
import salect.composeapp.generated.resources.pretendard_medium
import salect.composeapp.generated.resources.pretendard_regular
import salect.composeapp.generated.resources.space_grotesk_medium

/**
 * 피그마 텍스트 스타일을 옮긴 글꼴 토큰. 이름은 피그마 이름을 camelCase로 바꾼 것이다.
 * 이름과 값은 iOS의 `SalectTypography.swift`와 1:1로 맞춘다.
 */
object SalectTypography {
    // Display

    val displayBrandXL: TextStyle
        @Composable get() = style(spaceGrotesk(), size = 58, lineHeight = null, trackingPercent = -4f)

    // Heading

    val headingCampaignKR: TextStyle
        @Composable get() = style(pretendardMedium(), size = 29, lineHeight = 39, trackingPercent = 0f)

    val headingEditorialEN: TextStyle
        @Composable get() = style(spaceGrotesk(), size = 35, lineHeight = 46, trackingPercent = -3f)

    val headingScreenKR: TextStyle
        @Composable get() = style(pretendardMedium(), size = 27, lineHeight = 36, trackingPercent = -1.5f)

    val headingSectionKR: TextStyle
        @Composable get() = style(pretendardMedium(), size = 25, lineHeight = 36, trackingPercent = -1.5f)

    // Price

    val priceDisplay: TextStyle
        @Composable get() = style(spaceGrotesk(), size = 48, lineHeight = 62, trackingPercent = -3f)

    val priceLarge: TextStyle
        @Composable get() = style(spaceGrotesk(), size = 40, lineHeight = null, trackingPercent = -3f)

    val priceMedium: TextStyle
        @Composable get() = style(spaceGrotesk(), size = 23, lineHeight = null, trackingPercent = 0f)

    val priceList: TextStyle
        @Composable get() = style(spaceGrotesk(), size = 20, lineHeight = 26, trackingPercent = -1.5f)

    val priceSmall: TextStyle
        @Composable get() = style(spaceGrotesk(), size = 17, lineHeight = 24, trackingPercent = -1.5f)

    val priceXS: TextStyle
        @Composable get() = style(spaceGrotesk(), size = 14, lineHeight = 20, trackingPercent = -1f)

    // Body

    val bodyTitle: TextStyle
        @Composable get() = style(pretendardMedium(), size = 16, lineHeight = 24, trackingPercent = -1f)

    val bodyIntro: TextStyle
        @Composable get() = style(pretendardRegular(), size = 15, lineHeight = null, trackingPercent = 0f)

    val bodyEmphasis: TextStyle
        @Composable get() = style(pretendardMedium(), size = 14, lineHeight = 22, trackingPercent = -1f)

    val bodyDefault: TextStyle
        @Composable get() = style(pretendardRegular(), size = 14, lineHeight = 22, trackingPercent = -1f)

    val bodySmallEmphasis: TextStyle
        @Composable get() = style(pretendardMedium(), size = 13, lineHeight = 20, trackingPercent = -1f)

    val bodySmall: TextStyle
        @Composable get() = style(pretendardRegular(), size = 13, lineHeight = 20, trackingPercent = -1f)

    // Caption

    val captionEmphasis: TextStyle
        @Composable get() = style(pretendardMedium(), size = 12, lineHeight = 18, trackingPercent = -1f)

    val captionDefault: TextStyle
        @Composable get() = style(pretendardRegular(), size = 12, lineHeight = 18, trackingPercent = -1f)

    val captionMeta: TextStyle
        @Composable get() = style(pretendardRegular(), size = 11, lineHeight = 16, trackingPercent = -1f)

    // Number

    val numberCount: TextStyle
        @Composable get() = style(spaceGrotesk(), size = 23, lineHeight = 28, trackingPercent = -1.5f)

    // 속성

    @Composable
    private fun pretendardRegular(): FontFamily = FontFamily(Font(Res.font.pretendard_regular, FontWeight.Normal))

    @Composable
    private fun pretendardMedium(): FontFamily = FontFamily(Font(Res.font.pretendard_medium, FontWeight.Medium))

    @Composable
    private fun spaceGrotesk(): FontFamily = FontFamily(Font(Res.font.space_grotesk_medium, FontWeight.Medium))

    /**
     * [lineHeight]는 피그마의 행간(줄 전체 높이)이고, null이면 Auto로 글꼴의 기본 줄 높이를 쓴다.
     * [trackingPercent]는 피그마의 자간(글자 크기 대비 %)이다.
     */
    private fun style(fontFamily: FontFamily, size: Int, lineHeight: Int?, trackingPercent: Float): TextStyle =
        TextStyle(
            fontFamily = fontFamily,
            fontSize = size.sp,
            lineHeight = lineHeight?.sp ?: TextUnit.Unspecified,
            letterSpacing = (trackingPercent / 100).em,
            // 한 줄일 때도 높이가 피그마 행간과 같도록 위아래에 여백을 나눠 넣는다.
            lineHeightStyle = LineHeightStyle(
                alignment = LineHeightStyle.Alignment.Center,
                trim = LineHeightStyle.Trim.None
            )
        )
}
