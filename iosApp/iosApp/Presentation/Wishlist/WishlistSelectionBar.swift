import SwiftUI

/// 상품을 고르는 동안 하단 바 자리에 두는 삭제 버튼.
struct WishlistSelectionBar: View {
    private static let buttonHeight: CGFloat = 48

    private static let noteHeight: CGFloat = 18

    /// 홈 인디케이터 자리를 뺀 높이
    static let height = noteHeight + buttonHeight + SalectSpacing.space8 * 2

    /// 좁은 화면에서 안내 문구를 한 줄에 담으려고 줄일 수 있는 한도
    private static let noteMinimumScale: CGFloat = 0.8

    let count: Int

    let isDeleting: Bool

    let onClickDelete: () -> Void

    private var canDelete: Bool { count > 0 && !isDeleting }

    var body: some View {
        VStack(alignment: .leading, spacing: SalectSpacing.space8) {
            Text(WishlistStrings.deleteNote)
                .salectTypography(.captionDefault)
                .foregroundColor(SalectColors.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(Self.noteMinimumScale)
            Button(action: onClickDelete) {
                Text(WishlistStrings.deleteSelected(count))
                    .salectTypography(.bodyEmphasis)
                    .foregroundColor(canDelete ? SalectColors.textInverse : SalectColors.textDisabled)
                    .padding(.horizontal, SalectSpacing.space16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: Self.buttonHeight)
                    // 기본값으로 두면 버튼 색이 홈 인디케이터 자리까지 번진다.
                    .background(
                        canDelete ? SalectColors.bgInverse : SalectColors.bgActionDisabled,
                        ignoresSafeAreaEdges: []
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!canDelete)
        }
        .padding(.top, SalectSpacing.space8)
        .padding(.horizontal, SalectSpacing.layoutMargin)
        .overlay(alignment: .top) {
            SalectColors.borderDefault
                .frame(height: 1)
        }
        .background(SalectColors.bgDefault.ignoresSafeArea(edges: .bottom))
    }
}
