import Shared
import SwiftUI

/// 밑줄로 고른 분류를 표시하는 탭. 넘치면 가로로 스크롤한다.
struct WishlistCategoryTabs: View {
    private static let underlineHeight: CGFloat = 2

    /// 짧은 분류도 44pt 넘게 눌리도록 탭 사이 간격(24)을 양쪽 탭이 나눠 갖는다.
    private static let tabPadding = SalectSpacing.space12

    let categories: [WishlistCategoryCount]

    let totalCount: Int

    /// nil이면 전체 분류
    let selectedCategory: ProductCategory?

    let onSelect: (ProductCategory?) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                tab(nil, count: totalCount)
                ForEach(categories, id: \.category) { category in
                    tab(category.category, count: Int(category.count))
                }
            }
            .padding(.horizontal, SalectSpacing.layoutMargin - Self.tabPadding)
        }
        .frame(height: SalectSpacing.sizeTouchTarget)
        .background(alignment: .bottom) {
            SalectColors.borderDefault
                .frame(height: 1)
                .padding(.horizontal, SalectSpacing.layoutMargin)
        }
    }

    private func tab(_ category: ProductCategory?, count: Int) -> some View {
        let isSelected = category == selectedCategory

        return Button {
            onSelect(category)
        } label: {
            Text(WishlistStrings.categoryTab(category, count: count))
                .salectTypography(isSelected ? .bodySmallEmphasis : .bodySmall)
                .foregroundColor(isSelected ? SalectColors.textPrimary : SalectColors.textSecondary)
                .frame(height: SalectSpacing.sizeTouchTarget)
                .overlay(alignment: .bottom) {
                    if isSelected {
                        SalectColors.textPrimary
                            .frame(height: Self.underlineHeight)
                    }
                }
                .padding(.horizontal, Self.tabPadding)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
