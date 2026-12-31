import SwiftUI

/// 예산 중 쓴 비율을 보여 주는 막대. 쓴 만큼의 끝에 라임색 표시를 둔다.
struct SalectBudgetMeter: View {
    private static let endpointWidth: CGFloat = 4.5

    /// 0부터 1까지. 계산은 `shared`나 서버의 결과를 받는다.
    let usedRatio: CGFloat

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                SalectColors.borderBudgetTrack
                SalectColors.signalBudgetUsed
                    .overlay(alignment: .trailing) {
                        SalectColors.statusPositiveMarker
                            .frame(width: Self.endpointWidth)
                    }
                    .frame(width: proxy.size.width * usedRatio)
            }
        }
        .frame(height: SalectSpacing.space4)
        .accessibilityHidden(true)
    }
}
