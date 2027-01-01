import SwiftUI

/// 겹친 두 장의 종이 그림. 연결이 끊겼을 때는 앞장을 점선으로 그린다.
struct SalectStackIllustration: View {
    private static let size: CGFloat = 88

    private static let paperWidth: CGFloat = 55

    private static let paperHeight: CGFloat = 73.3

    private static let lineWidth: CGFloat = 1.375

    private static let dash: [CGFloat] = [3, 2]

    private static let frontLeading: CGFloat = 18.3

    private static let backTop: CGFloat = 14.7

    private static let markSize: CGFloat = 9.2

    private static let markOffset = CGSize(width: 27.5, height: 9.2)

    private static let offlineMarkOffset = CGSize(width: size - markSize, height: 0)

    let isOffline: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            paper(dash: [])
                .offset(y: Self.backTop)
            paper(dash: isOffline ? Self.dash : [])
                .offset(x: Self.frontLeading)
            SalectColors.accentLime
                .frame(width: Self.markSize, height: Self.markSize)
                .offset(isOffline ? Self.offlineMarkOffset : Self.markOffset)
        }
        .frame(width: Self.size, height: Self.size, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func paper(dash: [CGFloat]) -> some View {
        Rectangle()
            .strokeBorder(SalectColors.iconPrimary, style: StrokeStyle(lineWidth: Self.lineWidth, dash: dash))
            .background(SalectColors.bgDefault)
            .frame(width: Self.paperWidth, height: Self.paperHeight)
    }
}
