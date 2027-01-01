import Shared
import SwiftUI

/// 동의를 받는 약관 하나. 왼쪽을 누르면 동의하고, 오른쪽 화살표를 누르면 약관을 본다. 보여 줄 문서가 없으면 화살표를 숨긴다.
struct TermsRow: View {
    static let height: CGFloat = 56

    let terms: Terms

    let isAgreed: Bool

    let onAction: (TermsAction) -> Void

    var body: some View {
        HStack(spacing: SalectSpacing.space8) {
            agreeButton
            if terms.url != nil {
                detailButton
            }
        }
        .frame(height: Self.height)
    }

    private var agreeButton: some View {
        Button {
            onAction(.clickAgree(terms))
        } label: {
            HStack(spacing: SalectSpacing.space8) {
                SalectCheckbox(isChecked: isAgreed)
                Text(terms.isRequired ? TermsStrings.required : TermsStrings.optional)
                    .salectTypography(.bodySmall)
                    .foregroundColor(SalectColors.textSecondary)
                Text(terms.title)
                    .salectTypography(.bodyEmphasis)
                    .foregroundColor(SalectColors.textPrimary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isAgreed ? .isSelected : [])
    }

    private var detailButton: some View {
        Button {
            onAction(.clickDetail(terms))
        } label: {
            Image("IconChevronRight")
                .foregroundColor(SalectColors.iconPrimary)
                .frame(width: SalectSpacing.sizeTouchTarget, height: SalectSpacing.sizeTouchTarget, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(TermsStrings.detail(terms.title))
    }
}
