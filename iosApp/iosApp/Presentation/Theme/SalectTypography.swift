import SwiftUI
import UIKit

/// 피그마 텍스트 스타일을 옮긴 글꼴 토큰. 이름은 피그마 이름을 camelCase로 바꾼 것이다.
/// 글꼴만 쓰면 행간과 자간이 빠지므로 `Text(...).salectTypography(_:)`로 적용한다.
struct SalectTypography {
    /// 글꼴 파일의 PostScript 이름. 파일이 앱에 없으면 시스템 글꼴로 표시된다.
    private enum FontName {
        static let pretendardRegular = "Pretendard-Regular"

        static let pretendardMedium = "Pretendard-Medium"

        static let spaceGrotesk = "SpaceGrotesk-Medium"
    }

    // MARK: - Display

    static let displayBrandXL = SalectTypography(
        fontName: FontName.spaceGrotesk,
        size: 58,
        lineHeight: nil,
        trackingPercent: -4
    )

    // MARK: - Heading

    static let headingCampaignKR = SalectTypography(
        fontName: FontName.pretendardMedium,
        size: 29,
        lineHeight: 39,
        trackingPercent: 0
    )

    static let headingEditorialEN = SalectTypography(
        fontName: FontName.spaceGrotesk,
        size: 35,
        lineHeight: 46,
        trackingPercent: -3
    )

    static let headingScreenKR = SalectTypography(
        fontName: FontName.pretendardMedium,
        size: 27,
        lineHeight: 36,
        trackingPercent: -1.5
    )

    static let headingSectionKR = SalectTypography(
        fontName: FontName.pretendardMedium,
        size: 25,
        lineHeight: 36,
        trackingPercent: -1.5
    )

    // MARK: - Price

    static let priceDisplay = SalectTypography(
        fontName: FontName.spaceGrotesk,
        size: 48,
        lineHeight: 62,
        trackingPercent: -3
    )

    static let priceLarge = SalectTypography(
        fontName: FontName.spaceGrotesk,
        size: 40,
        lineHeight: nil,
        trackingPercent: -3
    )

    static let priceMedium = SalectTypography(
        fontName: FontName.spaceGrotesk,
        size: 23,
        lineHeight: nil,
        trackingPercent: 0
    )

    static let priceList = SalectTypography(
        fontName: FontName.spaceGrotesk,
        size: 20,
        lineHeight: 26,
        trackingPercent: -1.5
    )

    static let priceSmall = SalectTypography(
        fontName: FontName.spaceGrotesk,
        size: 17,
        lineHeight: 24,
        trackingPercent: -1.5
    )

    static let priceXS = SalectTypography(
        fontName: FontName.spaceGrotesk,
        size: 14,
        lineHeight: 20,
        trackingPercent: -1
    )

    // MARK: - Body

    static let bodyTitle = SalectTypography(
        fontName: FontName.pretendardMedium,
        size: 16,
        lineHeight: 24,
        trackingPercent: -1
    )

    static let bodyIntro = SalectTypography(
        fontName: FontName.pretendardRegular,
        size: 15,
        lineHeight: nil,
        trackingPercent: 0
    )

    static let bodyEmphasis = SalectTypography(
        fontName: FontName.pretendardMedium,
        size: 14,
        lineHeight: 22,
        trackingPercent: -1
    )

    static let bodyDefault = SalectTypography(
        fontName: FontName.pretendardRegular,
        size: 14,
        lineHeight: 22,
        trackingPercent: -1
    )

    static let bodySmallEmphasis = SalectTypography(
        fontName: FontName.pretendardMedium,
        size: 13,
        lineHeight: 20,
        trackingPercent: -1
    )

    static let bodySmall = SalectTypography(
        fontName: FontName.pretendardRegular,
        size: 13,
        lineHeight: 20,
        trackingPercent: -1
    )

    // MARK: - Caption

    static let captionEmphasis = SalectTypography(
        fontName: FontName.pretendardMedium,
        size: 12,
        lineHeight: 18,
        trackingPercent: -1
    )

    static let captionDefault = SalectTypography(
        fontName: FontName.pretendardRegular,
        size: 12,
        lineHeight: 18,
        trackingPercent: -1
    )

    static let captionMeta = SalectTypography(
        fontName: FontName.pretendardRegular,
        size: 11,
        lineHeight: 16,
        trackingPercent: -1
    )

    // MARK: - Number

    static let numberCount = SalectTypography(
        fontName: FontName.spaceGrotesk,
        size: 23,
        lineHeight: 28,
        trackingPercent: -1.5
    )

    // MARK: - 속성

    private let fontName: String

    private let size: CGFloat

    /// 피그마의 행간(줄 전체 높이). nil이면 Auto로, 글꼴의 기본 줄 높이를 쓴다.
    private let lineHeight: CGFloat?

    /// 피그마의 자간(글자 크기 대비 %).
    private let trackingPercent: CGFloat

    var font: Font {
        Font.custom(fontName, fixedSize: size)
    }

    var tracking: CGFloat {
        size * trackingPercent / 100
    }

    /// SwiftUI의 `lineSpacing`은 줄 사이의 여백이라, 피그마 행간에서 글꼴의 기본 줄 높이를 뺀다.
    var lineSpacing: CGFloat {
        let uiFont = UIFont(name: fontName, size: size) ?? .systemFont(ofSize: size)
        let naturalLineHeight = uiFont.lineHeight

        return max((lineHeight ?? naturalLineHeight) - naturalLineHeight, 0)
    }
}
