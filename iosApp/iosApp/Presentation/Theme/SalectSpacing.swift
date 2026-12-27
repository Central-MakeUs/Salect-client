import CoreGraphics

/// 피그마 `SALECT / Spacing` 변수를 옮긴 간격·크기·모서리 토큰. 이름은 피그마 이름을 camelCase로 바꾼 것이다.
enum SalectSpacing {
    // MARK: - space

    static let space2: CGFloat = 2

    static let space4: CGFloat = 4

    static let space6: CGFloat = 6

    static let space8: CGFloat = 8

    static let space10: CGFloat = 10

    static let space12: CGFloat = 12

    static let space16: CGFloat = 16

    static let space20: CGFloat = 20

    static let space24: CGFloat = 24

    static let space32: CGFloat = 32

    static let space48: CGFloat = 48

    // MARK: - size

    static let sizeActionHeight: CGFloat = 52

    static let sizeTouchTarget: CGFloat = 48

    // MARK: - radius

    static let radiusNone: CGFloat = 0

    static let radiusButton: CGFloat = 2

    static let radiusChip: CGFloat = 4

    static let radiusDialog: CGFloat = 8

    static let radiusFull: CGFloat = 999

    // MARK: - layout

    static let layoutMargin: CGFloat = space20

    static let layoutCardPadding: CGFloat = space16

    static let layoutInsetCore: CGFloat = space20

    static let layoutInsetEditorial: CGFloat = space24

    static let layoutInsetCompact: CGFloat = space16

    static let layoutGutter2up: CGFloat = space10

    static let layoutGutter3up: CGFloat = space6
}
