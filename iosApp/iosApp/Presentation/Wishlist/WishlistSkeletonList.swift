import SwiftUI

/// 피그마 `SALECT / Wishlist / Skeleton row`를 화면이 찰 만큼 쌓은 목록.
struct WishlistSkeletonList: View {
    private static let rows = Array(1...8)

    var body: some View {
        // 화면보다 긴 만큼은 아래로 잘라 낸다.
        Color.clear
            .overlay(alignment: .top) {
                VStack(spacing: 0) {
                    ForEach(Self.rows, id: \.self) { _ in
                        WishlistSkeletonRow()
                    }
                }
            }
            .clipped()
            .accessibilityElement()
            .accessibilityLabel(WishlistStrings.loading)
    }
}

private struct WishlistSkeletonRow: View {
    private static let rowTop: CGFloat = 3

    private static let textLeading = WishlistItemRow.imageWidth + SalectSpacing.space16

    private static let nameFrame = CGRect(x: textLeading, y: 4, width: 146, height: 14)

    private static let categoryFrame = CGRect(x: textLeading, y: 29, width: 60, height: 12)

    private static let priceFrame = CGRect(x: textLeading, y: 48, width: 94, height: 18)

    private static let signalFrame = CGRect(x: textLeading, y: 76, width: 150, height: 12)

    private static let pinSize = CGSize(width: 12, height: 18)

    var body: some View {
        ZStack(alignment: .topLeading) {
            SalectSkeleton()
                .frame(width: WishlistItemRow.imageWidth, height: WishlistItemRow.imageHeight)
            textBlock(Self.nameFrame)
            textBlock(Self.categoryFrame)
            textBlock(Self.priceFrame)
            textBlock(Self.signalFrame)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .overlay(alignment: .topTrailing) {
            block(Self.pinSize)
                .padding(.top, SalectSpacing.space2)
                .padding(.trailing, SalectSpacing.space2)
        }
        .padding(.top, Self.rowTop)
        .padding(.horizontal, SalectSpacing.layoutMargin)
        .frame(height: WishlistItemRow.height, alignment: .top)
    }

    private func block(_ size: CGSize) -> some View {
        SalectSkeleton()
            .frame(width: size.width, height: size.height)
            .cornerRadius(SalectSpacing.radiusButton)
    }

    private func textBlock(_ frame: CGRect) -> some View {
        block(frame.size)
            .padding(.top, frame.minY)
            .padding(.leading, frame.minX)
    }
}
