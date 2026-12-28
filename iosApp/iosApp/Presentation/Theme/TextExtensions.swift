import SwiftUI

extension Text {
    /// 글꼴, 자간, 행간을 한 번에 적용한다. 한 줄일 때도 높이가 피그마 행간과 같도록 위아래에 여백을 나눠 넣는다.
    func salectTypography(_ typography: SalectTypography) -> some View {
        font(typography.font)
            .tracking(typography.tracking)
            .lineSpacing(typography.lineSpacing)
            .padding(.vertical, typography.lineSpacing / 2)
    }
}
