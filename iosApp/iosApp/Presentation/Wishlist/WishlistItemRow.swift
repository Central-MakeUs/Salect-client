import Shared
import SwiftUI

/// 피그마 `SALECT / Wishlist / Product row`. 고르는 동안에는 핀 대신 왼쪽에 체크박스를 둔다.
struct WishlistItemRow: View {
    static let height: CGFloat = 106

    static let imageWidth: CGFloat = 72

    static let imageHeight: CGFloat = 90

    /// 핀 그림의 가운데가 상품명 가운데에 오도록 터치 영역 위에서 띄우는 만큼
    private static let pinTop: CGFloat = 4

    /// 핀 터치 영역이 오른쪽 여백으로 넘치는 만큼
    private static let pinOverflow: CGFloat = 18

    private static let markerSize: CGFloat = 8

    let row: WishlistRowItem

    let isSelecting: Bool

    let isSelected: Bool

    let onAction: (WishlistAction) -> Void

    private var isPositive: Bool { row.signal == .lower || row.signal == .lowest }

    var body: some View {
        if isSelecting {
            Button {
                onAction(.toggleSelection(id: row.id))
            } label: {
                HStack(spacing: 0) {
                    SalectCheckbox(isChecked: isSelected)
                        .frame(width: SalectSpacing.sizeTouchTarget, height: SalectSpacing.sizeTouchTarget)
                    product
                }
                .padding(.leading, SalectSpacing.space8)
                .padding(.trailing, SalectSpacing.layoutMargin)
                .frame(height: Self.height)
                .background(isSelected ? SalectColors.bgSubtle : SalectColors.bgDefault)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        } else {
            product
                .accessibilityElement(children: .combine)
                .overlay(alignment: .topTrailing) {
                    pinButton
                        .offset(x: Self.pinOverflow)
                }
                .padding(.horizontal, SalectSpacing.layoutMargin)
                .frame(height: Self.height)
        }
    }

    private var product: some View {
        HStack(spacing: SalectSpacing.space16) {
            // 서버 응답에 상품 이미지가 없어 기본 이미지를 보여 준다.
            SalectProductImage(state: .unavailable)
                .frame(width: Self.imageWidth, height: Self.imageHeight)
            information
        }
    }

    private var information: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(row.item.name)
                .salectTypography(.bodyDefault)
                .foregroundColor(SalectColors.textPrimary)
                .lineLimit(1)
                .padding(.trailing, SalectSpacing.space24)
            Spacer(minLength: 0)
            Text(WishlistStrings.categoryName(row.item.category))
                .salectTypography(.captionMeta)
                .foregroundColor(SalectColors.textSecondary)
            Spacer(minLength: 0)
            Text(SalectPriceFormatter.price(row.item.salePrice))
                .salectTypography(.priceSmall)
                .foregroundColor(SalectColors.textPrimary)
            Spacer(minLength: 0)
            signal
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: Self.imageHeight)
    }

    private var signal: some View {
        HStack(spacing: SalectSpacing.space6) {
            (isPositive ? SalectColors.statusPositiveMarker : SalectColors.statusUnknownMarker)
                .frame(width: Self.markerSize, height: Self.markerSize)
            Text(
                WishlistStrings.signal(
                    row.signal,
                    discountRate: row.item.priceComparison.realDiscountRate?.int32Value ?? 0
                )
            )
            .salectTypography(.captionDefault)
            .foregroundColor(row.signal == .insufficient ? SalectColors.textSecondary : SalectColors.textPrimary)
            .lineLimit(1)
        }
    }

    private var pinButton: some View {
        Button {
            onAction(.clickPin(id: row.id))
        } label: {
            Image(row.item.isPinned ? "IconPinFilled" : "IconPin")
                .foregroundColor(row.item.isPinned ? SalectColors.iconPrimary : SalectColors.iconSecondary)
                .padding(.top, Self.pinTop)
                .frame(
                    width: SalectSpacing.sizeTouchTarget,
                    height: SalectSpacing.sizeTouchTarget,
                    alignment: .top
                )
                .contentShape(Rectangle())
        }
        // List 안에서는 기본 버튼 스타일이 줄 전체를 누르는 영역으로 만든다.
        .buttonStyle(.plain)
        .accessibilityLabel(row.item.isPinned ? WishlistStrings.unpin : WishlistStrings.pin)
    }
}
