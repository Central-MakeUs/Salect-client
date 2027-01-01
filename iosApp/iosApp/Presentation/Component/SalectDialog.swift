import SwiftUI

/// 화면 가운데에 띄우는 확인 팝업. 제목과 설명 아래에 내용을 두고, [취소]와 실행 버튼을 나란히 둔다.
struct SalectDialog<Content: View>: View {
    private static var maxWidth: CGFloat { 326 }

    private static var buttonHeight: CGFloat { 48 }

    let title: String

    let description: String

    let cancelTitle: String

    let confirmTitle: String

    /// 실행하는 동안에는 두 버튼을 모두 막는다.
    let isProcessing: Bool

    let onCancel: () -> Void

    let onConfirm: () -> Void

    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            SalectColors.surfaceOverlay
                .ignoresSafeArea()
                .accessibilityHidden(true)
            VStack(spacing: SalectSpacing.space24) {
                message
                content()
                actions
            }
            .padding(SalectSpacing.space24)
            .background(SalectColors.surfaceSheet)
            .cornerRadius(SalectSpacing.radiusDialog)
            .frame(maxWidth: Self.maxWidth)
            .padding(.horizontal, SalectSpacing.layoutMargin)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, onCancel)
        }
    }

    private var message: some View {
        VStack(alignment: .leading, spacing: SalectSpacing.space4) {
            Text(title)
                .salectTypography(.bodyTitle)
                .foregroundColor(SalectColors.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(description)
                .salectTypography(.bodySmall)
                .foregroundColor(SalectColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var actions: some View {
        HStack(spacing: SalectSpacing.space8) {
            Button(action: onCancel) {
                buttonLabel(cancelTitle, color: SalectColors.textPrimary)
                    .background(SalectColors.bgDefault)
                    .overlay(Rectangle().strokeBorder(SalectColors.borderStrong, lineWidth: 1))
            }
            Button(action: onConfirm) {
                buttonLabel(confirmTitle, color: SalectColors.textInverse)
                    .background(SalectColors.bgInverse)
            }
        }
        .buttonStyle(.plain)
        .disabled(isProcessing)
    }

    private func buttonLabel(_ title: String, color: Color) -> some View {
        Text(title)
            .salectTypography(.bodyEmphasis)
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .frame(height: Self.buttonHeight)
            .contentShape(Rectangle())
    }
}
