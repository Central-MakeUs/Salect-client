import SwiftUI

/// 화면이나 시트를 닫는 X 버튼. 바깥 여백은 쓰는 쪽에서 준다.
struct SalectCloseButton: View {
    let label: String

    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            Image("IconClose")
                .foregroundColor(SalectColors.iconPrimary)
                .frame(width: SalectSpacing.sizeTouchTarget, height: SalectSpacing.sizeTouchTarget)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }
}
