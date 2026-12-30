import SwiftUI

/// 장면마다 움직임이 시작되는 시각만 조금 다른 키워드·제목·설명 묶음.
struct OnboardingMessageView: View {
    private static let signalSize: CGFloat = SalectSpacing.space8

    let keyword: String

    let title: String

    let description: String

    /// 키워드가 나타나기 시작하는 시각(초)
    let delay: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .lastTextBaseline, spacing: SalectSpacing.space8) {
                Text(keyword)
                    .salectTypography(.displayBrandXL)
                    .foregroundColor(SalectColors.textPrimary)
                    .salectEntrance(OnboardingMotion.Message.keyword.delayed(by: delay))
                SalectColors.accentLime
                    .frame(width: Self.signalSize, height: Self.signalSize)
                    .salectEntrance(OnboardingMotion.Message.marker.delayed(by: delay))
                    .accessibilityHidden(true)
            }
            Text(title)
                .salectTypography(.headingCampaignKR)
                .foregroundColor(SalectColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, SalectSpacing.space6)
                .salectEntrance(OnboardingMotion.Message.title.delayed(by: delay))
            Text(description)
                .salectTypography(.bodyIntro)
                .foregroundColor(SalectColors.textSecondary)
                .padding(.top, SalectSpacing.space8)
                .salectEntrance(OnboardingMotion.Message.description.delayed(by: delay))
        }
    }
}
