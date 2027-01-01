import Shared
import SwiftUI

/// 피그마 02-4b. 저장한 조합에 든 상품을 지우기 전에 조합이 어떻게 바뀌는지 알린다.
struct WishlistDeletionDialog: View {
    private static let imageWidth: CGFloat = 40

    private static let imageHeight: CGFloat = 50

    /// 상품은 이만큼만 보여 주고 나머지는 개수로 알린다.
    private static let maxRowCount = 3

    let deletion: WishlistDeletion

    let images: [Int64: SalectProductImageState]

    let isDeleting: Bool

    let onAction: (WishlistAction) -> Void

    private var hiddenCount: Int { max(deletion.affectedItems.count - Self.maxRowCount, 0) }

    var body: some View {
        SalectDialog(
            title: WishlistStrings.deletionTitle(deletion),
            description: WishlistStrings.deletionDescription(deletion),
            cancelTitle: WishlistStrings.cancel,
            confirmTitle: WishlistStrings.confirmDelete,
            isProcessing: isDeleting,
            onCancel: { onAction(.cancelDelete) },
            onConfirm: { onAction(.confirmDelete) },
            content: { itemList }
        )
    }

    private var itemList: some View {
        VStack(alignment: .leading, spacing: 0) {
            divider
            ForEach(deletion.affectedItems.prefix(Self.maxRowCount), id: \.item.id, content: itemRow)
            if hiddenCount > 0 {
                Text(WishlistStrings.deletionMore(hiddenCount))
                    .salectTypography(.captionDefault)
                    .foregroundColor(SalectColors.textSecondary)
                    .padding(.vertical, SalectSpacing.space12)
            }
            divider
        }
    }

    private var divider: some View {
        SalectColors.borderDefault
            .frame(height: 1)
    }

    private func itemRow(_ affected: WishlistDeletionItem) -> some View {
        HStack(spacing: SalectSpacing.space12) {
            SalectProductImage(state: images[affected.item.id] ?? .loading)
                .frame(width: Self.imageWidth, height: Self.imageHeight)
            VStack(alignment: .leading, spacing: SalectSpacing.space4) {
                Text(affected.item.name)
                    .salectTypography(.bodySmallEmphasis)
                    .foregroundColor(SalectColors.textPrimary)
                    .lineLimit(1)
                HStack(spacing: SalectSpacing.space6) {
                    Text(WishlistStrings.combination)
                        .salectTypography(.captionMeta)
                        .foregroundColor(SalectColors.textInverse)
                        .padding(.horizontal, SalectSpacing.space6)
                        .background(SalectColors.bgInverse)
                    Text(WishlistStrings.combinationName(affected))
                        .salectTypography(.captionDefault)
                        .foregroundColor(SalectColors.textSecondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, SalectSpacing.space10)
        .accessibilityElement(children: .combine)
        .onAppear { onAction(.showItem(id: affected.item.id)) }
    }
}
