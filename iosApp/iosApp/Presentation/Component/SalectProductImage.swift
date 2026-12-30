import SwiftUI

/// 상품 사진. 받는 중에는 스켈레톤을, 사진이 없으면 디자인 시스템의 상품 기본 이미지를 보여 준다.
struct SalectProductImage: View {
    let state: SalectProductImageState

    var body: some View {
        Color.clear
            .overlay { content }
            .clipped()
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .loading:
            SalectSkeleton()
        case .loaded(let image):
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        case .unavailable:
            SalectColors.surfaceImagePlaceholder
                .overlay {
                    Image("IconHanger")
                        .foregroundColor(SalectColors.iconPlaceholder)
                }
        }
    }
}
