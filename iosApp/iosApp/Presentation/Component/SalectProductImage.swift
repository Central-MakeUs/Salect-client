import SwiftUI

/// 상품 사진. 사진이 없으면 디자인 시스템의 상품 기본 이미지를 보여 준다.
struct SalectProductImage: View {
    let image: UIImage?

    var body: some View {
        SalectColors.surfaceImagePlaceholder
            .overlay {
                if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image("IconHanger")
                        .foregroundColor(SalectColors.iconPlaceholder)
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}
