import SwiftUI

/// 피그마 `SALECT / Control / Checkbox`. 누르는 동작과 접근성은 감싸는 버튼이 맡는다.
struct SalectCheckbox: View {
    private static let boxSize: CGFloat = 20

    let isChecked: Bool

    var body: some View {
        ZStack {
            if isChecked {
                SalectColors.bgInverse
                Image("IconCheck")
                    .foregroundColor(SalectColors.accentLime)
            } else {
                Rectangle()
                    .strokeBorder(SalectColors.borderStrong)
            }
        }
        .frame(width: Self.boxSize, height: Self.boxSize)
        .padding(SalectSpacing.space2)
        .accessibilityHidden(true)
    }
}
