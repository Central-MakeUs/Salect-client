import SwiftUI

/// 피그마 `SALECT / Control / Checkbox`의 그림. 누르는 동작과 접근성 설명은 쓰는 쪽에서 준다.
struct SalectCheckbox: View {
    private static let boxSize: CGFloat = 20

    private static let checkedBorderWidth: CGFloat = 1.5

    let isChecked: Bool

    var body: some View {
        Rectangle()
            .fill(isChecked ? SalectColors.bgInverse : SalectColors.bgDefault)
            .overlay {
                Rectangle()
                    .strokeBorder(SalectColors.borderStrong, lineWidth: isChecked ? Self.checkedBorderWidth : 1)
            }
            .overlay {
                if isChecked {
                    Image("IconCheck")
                        .foregroundColor(SalectColors.accentLime)
                }
            }
            .frame(width: Self.boxSize, height: Self.boxSize)
            .frame(width: SalectSpacing.space24, height: SalectSpacing.space24)
            .accessibilityHidden(true)
    }
}
