import CoreGraphics

/// 390×844 시안의 세로 배치. 화면이 낮으면 그림 영역만 줄이고 글과 버튼 크기는 유지한다.
struct OnboardingLayout {
    static let progressTop: CGFloat = 25

    static let progressWidth: CGFloat = 64

    static let sectionSpacing: CGFloat = SalectSpacing.space32

    /// 버튼 아래부터 안전 영역까지. 로그인 문구가 들어가는 자리라 문구가 없는 장면에서도 비워 둔다.
    static let footerHeight: CGFloat = 42

    private static let maxVisualHeight: CGFloat = 324

    private static let minVisualHeight: CGFloat = 230

    /// 키워드부터 설명까지의 높이
    private static let messageHeight: CGFloat = 185

    private static let minBottomSpacing: CGFloat = SalectSpacing.space16

    let visualHeight: CGFloat

    /// 그림을 줄여도 들어가지 않는 화면에서만 스크롤한다.
    let isScrollRequired: Bool

    init(availableHeight: CGFloat) {
        let fixedHeight = Self.progressTop + SalectSpacing.space4 + Self.sectionSpacing * 2 + Self.messageHeight
            + Self.minBottomSpacing + SalectSpacing.sizeActionHeight + Self.footerHeight
        let remainingHeight = availableHeight - fixedHeight

        visualHeight = min(max(remainingHeight, Self.minVisualHeight), Self.maxVisualHeight)
        isScrollRequired = remainingHeight < Self.minVisualHeight
    }
}
