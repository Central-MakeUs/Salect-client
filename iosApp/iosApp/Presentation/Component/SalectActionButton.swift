import SwiftUI

/// 피그마 `SALECT / Action / Button`의 Primary. 왼쪽에 문구, 오른쪽에 화살표를 둔다.
struct SalectActionButton: View {
    let title: String

    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            HStack {
                Text(title)
                    .salectTypography(.bodyEmphasis)
                    .foregroundColor(SalectColors.textInverse)
                Spacer()
                Image("IconArrowRight")
                    .foregroundColor(SalectColors.accentLime)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, SalectSpacing.space16)
        }
        .buttonStyle(ActionButtonStyle())
    }
}

private struct ActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .frame(height: SalectSpacing.sizeActionHeight)
            .background(configuration.isPressed ? SalectColors.bgActionPressed : SalectColors.bgInverse)
    }
}
