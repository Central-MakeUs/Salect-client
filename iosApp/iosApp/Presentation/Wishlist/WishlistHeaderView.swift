import Shared
import SwiftUI

/// 제목, 분류 탭, 고정 상품·정렬·선택 줄.
struct WishlistHeaderView: View {
    private static let titleRowHeight: CGFloat = 52

    private static let brandMarkBottom: CGFloat = 9

    /// 제목 줄(52)과 분류 탭(48) 사이. 구분선까지 더해 머리말 높이가 151이 된다.
    private static let categoryTop: CGFloat = 2

    private static let selectAllWidth: CGFloat = 70

    let uiState: WishlistUiState

    let onAction: (WishlistAction) -> Void

    var body: some View {
        VStack(spacing: 0) {
            titleRow
            if uiState.isLoading {
                WishlistSkeletonFilters()
                    .padding(.top, Self.categoryTop)
            } else if !uiState.items.isEmpty {
                WishlistCategoryTabs(
                    categories: uiState.categories,
                    totalCount: uiState.items.count,
                    selectedCategory: uiState.selectedCategory,
                    onSelect: { onAction(.selectCategory($0)) }
                )
                .padding(.top, Self.categoryTop)
                filterRow
                SalectColors.borderDefault
                    .frame(height: 1)
            }
        }
    }

    private var titleRow: some View {
        HStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: SalectSpacing.space4) {
                Text(WishlistStrings.title)
                    .salectTypography(.headingEditorialEN)
                    .foregroundColor(SalectColors.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                SalectColors.accentLime
                    .frame(width: SalectSpacing.space8, height: SalectSpacing.space8)
                    .padding(.bottom, Self.brandMarkBottom)
                    .accessibilityHidden(true)
            }
            Spacer(minLength: 0)
            if uiState.isSelecting {
                textButton(WishlistStrings.cancel, typography: .bodyEmphasis) { onAction(.cancelSelecting) }
            } else {
                iconButton("IconPlus", label: WishlistStrings.add) { onAction(.clickCapture) }
                iconButton("IconMenu", label: WishlistStrings.menu) { onAction(.clickMenu) }
            }
        }
        .frame(height: Self.titleRowHeight)
        .padding(.leading, SalectSpacing.layoutMargin)
        .padding(.trailing, SalectSpacing.space8)
    }

    private var filterRow: some View {
        HStack(spacing: SalectSpacing.space8) {
            pinnedFilter
            Spacer(minLength: 0)
            if uiState.isSelecting {
                Text(WishlistStrings.selectedCount(uiState.selectedIds.count))
                    .salectTypography(.bodySmall)
                    .foregroundColor(SalectColors.textSecondary)
                textButton(
                    uiState.isAllSelected ? WishlistStrings.deselectAll : WishlistStrings.selectAll,
                    minWidth: Self.selectAllWidth
                ) { onAction(.toggleSelectAll) }
            } else {
                sortMenu
                textButton(WishlistStrings.select) { onAction(.startSelecting) }
            }
        }
        .padding(.leading, SalectSpacing.layoutMargin)
        .padding(.trailing, SalectSpacing.layoutMargin)
    }

    private var pinnedFilter: some View {
        Button {
            onAction(.togglePinnedOnly)
        } label: {
            HStack(spacing: SalectSpacing.space8) {
                SalectCheckbox(isChecked: uiState.isPinnedOnly)
                Text(WishlistStrings.pinnedOnly)
                    .salectTypography(.bodySmall)
                    .foregroundColor(SalectColors.textPrimary)
                Text("\(uiState.pinnedCount)")
                    .salectTypography(.priceXS)
                    .foregroundColor(SalectColors.textSecondary)
            }
            .frame(height: SalectSpacing.sizeTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(uiState.isPinnedOnly ? .isSelected : [])
    }

    private var sortMenu: some View {
        Menu {
            ForEach([WishlistSort.recentlyAdded, .highestDiscount, .lowestPrice], id: \.self) { sort in
                Button {
                    onAction(.selectSort(sort))
                } label: {
                    if sort == uiState.sort {
                        Label(WishlistStrings.sortName(sort), systemImage: "checkmark")
                    } else {
                        Text(WishlistStrings.sortName(sort))
                    }
                }
            }
        } label: {
            HStack(spacing: SalectSpacing.space4) {
                Text(WishlistStrings.sortName(uiState.sort))
                    .salectTypography(.bodySmall)
                    .foregroundColor(SalectColors.textPrimary)
                Image("IconChevronDown")
                    .foregroundColor(SalectColors.iconPrimary)
            }
            .frame(height: SalectSpacing.sizeTouchTarget)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(WishlistStrings.sort)
        .accessibilityValue(WishlistStrings.sortName(uiState.sort))
    }

    private func iconButton(_ name: String, label: String, onClick: @escaping () -> Void) -> some View {
        Button(action: onClick) {
            Image(name)
                .foregroundColor(SalectColors.iconPrimary)
                .frame(width: SalectSpacing.sizeTouchTarget, height: SalectSpacing.sizeTouchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func textButton(
        _ title: String,
        typography: SalectTypography = .bodySmallEmphasis,
        minWidth: CGFloat = SalectSpacing.sizeTouchTarget,
        onClick: @escaping () -> Void
    ) -> some View {
        Button(action: onClick) {
            Text(title)
                .salectTypography(typography)
                .foregroundColor(SalectColors.textPrimary)
                .fixedSize()
                .frame(minWidth: minWidth, minHeight: SalectSpacing.sizeTouchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
