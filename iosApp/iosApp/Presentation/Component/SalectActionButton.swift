import SwiftUI

/// 피그마 `SALECT / Action / Button`의 Primary. 왼쪽에 문구, 오른쪽에 화살표를 둔다.
/// 누를 수 없을 때는 화살표를 숨기고, 진행 중이면 화살표 자리에 로딩을 보여 준다.
struct SalectActionButton: View {
    let title: String

    var isLoading = false

    let onClick: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: onClick) {
            HStack {
                Text(title)
                    .salectTypography(.bodyEmphasis)
                    .foregroundColor(isEnabled ? SalectColors.textInverse : SalectColors.textDisabled)
                Spacer()
                if isLoading {
                    ProgressView()
                        .tint(SalectColors.accentLime)
                } else if isEnabled {
                    Image("IconArrowRight")
                        .foregroundColor(SalectColors.accentLime)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, SalectSpacing.space16)
        }
        .buttonStyle(ActionButtonStyle())
        .allowsHitTesting(!isLoading)
    }
}

private struct ActionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    private func background(isPressed: Bool) -> Color {
        if isEnabled {
            return isPressed ? SalectColors.bgActionPressed : SalectColors.bgInverse
        } else {
            return SalectColors.bgActionDisabled
        }
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .frame(height: SalectSpacing.sizeActionHeight)
            .background(background(isPressed: configuration.isPressed))
    }
}
