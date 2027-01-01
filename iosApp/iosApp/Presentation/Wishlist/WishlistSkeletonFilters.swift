import SwiftUI

/// 불러오는 동안 분류 탭과 고정 상품·정렬 줄 자리를 채운다.
struct WishlistSkeletonFilters: View {
    private static let categoryWidths: [CGFloat] = [44, 52, 40, 41, 39]

    private static let categoryHeight: CGFloat = 12

    private static let pinnedWidth: CGFloat = 115

    private static let sortWidth: CGFloat = 87

    private static let selectWidth: CGFloat = 30

    private static let actionHeight: CGFloat = 20

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: SalectSpacing.space24) {
                ForEach(Self.categoryWidths, id: \.self, content: categoryBlock)
                Spacer(minLength: 0)
            }
            .frame(height: SalectSpacing.sizeTouchTarget)
            .overlay(alignment: .bottom) { line }
            .padding(.horizontal, SalectSpacing.layoutMargin)
            HStack(spacing: SalectSpacing.space12) {
                SalectSkeleton()
                    .frame(width: Self.pinnedWidth, height: SalectSpacing.space24)
                    .cornerRadius(SalectSpacing.radiusButton)
                Spacer(minLength: 0)
                actionBlock(width: Self.sortWidth)
                actionBlock(width: Self.selectWidth)
            }
            .frame(height: SalectSpacing.sizeTouchTarget)
            .padding(.leading, SalectSpacing.layoutMargin)
            .padding(.trailing, SalectSpacing.layoutMargin + SalectSpacing.space10)
            line
        }
        .accessibilityHidden(true)
    }

    private var line: some View {
        SalectColors.borderDefault
            .frame(height: 1)
    }

    private func categoryBlock(_ width: CGFloat) -> some View {
        SalectSkeleton()
            .frame(width: width, height: Self.categoryHeight)
            .cornerRadius(SalectSpacing.radiusButton)
    }

    private func actionBlock(width: CGFloat) -> some View {
        SalectSkeleton()
            .frame(width: width, height: Self.actionHeight)
            .cornerRadius(SalectSpacing.radiusButton)
    }
}
