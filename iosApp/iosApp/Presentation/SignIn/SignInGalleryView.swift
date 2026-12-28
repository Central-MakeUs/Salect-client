import SwiftUI

/// 방금 담은 상품 사진. 담은 순서대로 최대 3장을 보여 주고 나머지는 +N으로 표시한다.
struct SignInGalleryView: View {
    private static let maxImageCount = 3

    let products: [SignInProduct]

    let width: CGFloat

    let height: CGFloat

    private var columnWidth: CGFloat {
        (width - SalectSpacing.layoutGutter3up * 2) / 3
    }

    private var sideProducts: ArraySlice<SignInProduct> {
        products.prefix(Self.maxImageCount).dropFirst()
    }

    private var hiddenCount: Int {
        max(products.count - Self.maxImageCount, 0)
    }

    var body: some View {
        HStack(spacing: SalectSpacing.layoutGutter3up) {
            if let product = products.first {
                SalectProductImage(state: product.imageState)
            }
            if !sideProducts.isEmpty {
                VStack(spacing: SalectSpacing.space8) {
                    ForEach(sideProducts) { product in
                        SalectProductImage(state: product.imageState)
                    }
                }
                .frame(width: columnWidth)
                .overlay(alignment: .bottomTrailing) {
                    if hiddenCount > 0 {
                        moreBadge
                    }
                }
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }

    private var moreBadge: some View {
        Text(SignInStrings.more(hiddenCount))
            .salectTypography(.priceXS)
            .foregroundColor(SalectColors.accentLime)
            .padding(.horizontal, SalectSpacing.space8)
            .padding(.vertical, SalectSpacing.space2)
            .background(SalectColors.bgInverse)
    }
}
