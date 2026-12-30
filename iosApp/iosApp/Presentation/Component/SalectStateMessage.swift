import SwiftUI

/// 빈 상태와 실패 상태를 알리는 가운데 문구. 버튼은 할 수 있는 일이 있을 때만 둔다.
struct SalectStateMessage: View {
    let title: String

    let description: String

    var buttonTitle: String?

    var onClick: () -> Void = {}

    var body: some View {
        VStack(spacing: SalectSpacing.space24) {
            VStack(spacing: SalectSpacing.space8) {
                Text(title)
                    .salectTypography(.bodyTitle)
                    .foregroundColor(SalectColors.textPrimary)
                Text(description)
                    .salectTypography(.bodySmall)
                    .foregroundColor(SalectColors.textSecondary)
            }
            .multilineTextAlignment(.center)
            if let buttonTitle = buttonTitle {
                SalectActionButton(title: buttonTitle, onClick: onClick)
            }
        }
        .padding(.horizontal, SalectSpacing.layoutMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
