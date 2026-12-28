import CoreGraphics

/// 390×844 시안의 세로 배치. 화면이 낮으면 상품 사진 영역만 줄인다.
struct SignInLayout {
    static let titleTop: CGFloat = 65

    static let bottomSpacing: CGFloat = 14

    static let sectionSpacing: CGFloat = SalectSpacing.space24

    private static let maxGalleryHeight: CGFloat = 280

    private static let minGalleryHeight: CGFloat = 180

    /// 제목, 상품 수, 가입 이점, 로그인 버튼과 그 사이 간격
    private static let fixedHeight: CGFloat = 413

    let galleryHeight: CGFloat

    /// 사진을 줄여도 들어가지 않는 화면에서만 스크롤한다.
    let isScrollRequired: Bool

    init(availableHeight: CGFloat) {
        let remainingHeight = availableHeight - Self.fixedHeight

        galleryHeight = min(max(remainingHeight, Self.minGalleryHeight), Self.maxGalleryHeight)
        isScrollRequired = remainingHeight < Self.minGalleryHeight
    }
}
