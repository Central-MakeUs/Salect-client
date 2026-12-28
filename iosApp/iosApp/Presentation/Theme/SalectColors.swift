import SwiftUI

/// 피그마 `SALECT / Color` 변수를 옮긴 용도별 색상 토큰. 이름은 피그마 이름을 camelCase로 바꾼 것이다.
/// 다크 모드는 미정이라 라이트 값만 있다. 이름과 값은 Compose의 `SalectColors.kt`와 1:1로 맞춘다.
enum SalectColors {
    /// 피그마 `SALECT / Primitives`. 화면에서 직접 쓰지 않도록 이 파일 안에서만 쓴다.
    private enum Primitive {
        static let ink = Color(hex: 0x191919)

        static let inkPressed = Color(hex: 0x2C2C2A)

        static let inkOverlay40 = Color(hex: 0x191919, opacity: 0.4)

        static let white = Color(hex: 0xFFFFFF)

        static let lime = Color(hex: 0xD4E85A)

        static let limeEdge = Color(hex: 0x78892C)

        static let warm50 = Color(hex: 0xF6F6F2)

        static let warm200 = Color(hex: 0xE5E5DE)

        static let gray50 = Color(hex: 0xF7F7F4)

        static let grayBorder = Color(hex: 0xEAEAE5)

        static let gray300 = Color(hex: 0xB4B6AC)

        static let gray400 = Color(hex: 0x8A8B84)

        static let grayDisabled = Color(hex: 0xA3A49D)

        static let muted = Color(hex: 0x62645D)

        static let redDanger = Color(hex: 0xB43522)

        static let kakaoYellow = Color(hex: 0xFEE500)
    }

    // MARK: - text

    static let textPrimary = Primitive.ink

    static let textInverse = Primitive.white

    static let textSecondary = Primitive.muted

    static let textPlaceholder = Primitive.muted

    static let textDisabled = Primitive.grayDisabled

    // MARK: - icon

    static let iconPrimary = Primitive.ink

    static let iconInverse = Primitive.white

    static let iconSecondary = Primitive.muted

    static let iconPlaceholder = Primitive.muted

    // MARK: - bg

    static let bgDefault = Primitive.white

    static let bgInverse = Primitive.ink

    static let bgSubtle = Primitive.gray50

    static let bgActionPressed = Primitive.inkPressed

    static let bgActionDisabled = Primitive.gray50

    // MARK: - border

    static let borderStrong = Primitive.ink

    static let borderInputFocus = Primitive.ink

    static let borderDefault = Primitive.grayBorder

    static let borderBudgetTrack = Primitive.warm200

    static let borderInputError = Primitive.redDanger

    // MARK: - surface

    static let surfaceSheet = Primitive.white

    static let surfacePriceSummary = Primitive.warm50

    static let surfaceImagePlaceholder = Primitive.warm50

    static let surfaceOverlay = Primitive.inkOverlay40

    // MARK: - status

    static let statusPositiveMarker = Primitive.lime

    static let statusPositiveText = Primitive.ink

    static let statusPositiveMarkerEdge = Primitive.limeEdge

    static let statusNeutralMarker = Primitive.gray300

    static let statusNeutralText = Primitive.muted

    static let statusUnknownMarker = Primitive.gray400

    static let statusDangerMarker = Primitive.redDanger

    static let statusDangerText = Primitive.redDanger

    // MARK: - accent

    static let accentLime = Primitive.lime

    // MARK: - signal

    static let signalBudgetUsed = Primitive.ink

    // MARK: - provider

    static let providerKakaoBg = Primitive.kakaoYellow

    // MARK: - skeleton

    static let skeletonBase = Primitive.grayBorder

    static let skeletonHighlight = Primitive.gray50
}

private extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
