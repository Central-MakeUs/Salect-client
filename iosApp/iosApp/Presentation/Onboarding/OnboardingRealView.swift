import SwiftUI

/// REAL 장면의 그림. 왼쪽 두 칸에 화보, 오른쪽 한 칸에 가격 비교 예시를 둔다.
struct OnboardingRealView: View {
    /// 가격 비교 칸에서 상품 사진을 뺀 나머지 높이
    private static let comparisonTextHeight: CGFloat = 172

    /// 좁은 화면에서 가격이 잘리지 않게 줄이는 한도
    private static let minPriceScale: CGFloat = 0.8

    let width: CGFloat

    let height: CGFloat

    private var columnWidth: CGFloat {
        (width - SalectSpacing.layoutGutter3up * 2) / 3
    }

    var body: some View {
        HStack(alignment: .top, spacing: SalectSpacing.layoutGutter3up) {
            SalectProductImage(state: OnboardingSample.imageState(named: OnboardingSample.portraitImageName))
                .frame(width: columnWidth * 2 + SalectSpacing.layoutGutter3up, height: height)
                .salectEntrance(OnboardingMotion.Real.portrait)
            comparison
                .frame(width: columnWidth, alignment: .leading)
        }
        .frame(height: height, alignment: .top)
    }

    private var comparison: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(OnboardingStrings.comparisonExample)
                .salectTypography(.bodySmallEmphasis)
                .foregroundColor(SalectColors.textSecondary)
                .salectEntrance(OnboardingMotion.Real.example)
            SalectProductImage(state: OnboardingSample.imageState(named: OnboardingSample.coat.imageName))
                .frame(height: height - Self.comparisonTextHeight)
                .padding(.top, SalectSpacing.space4)
                .salectEntrance(OnboardingMotion.Real.coat)
            Text(OnboardingStrings.lowestRecordedPrice)
                .salectTypography(.bodySmall)
                .foregroundColor(SalectColors.textSecondary)
                .padding(.top, SalectSpacing.space12)
                .salectEntrance(OnboardingMotion.Real.lowestRecordedPriceLabel)
            Text(SalectPriceFormatter.price(OnboardingSample.lowestRecordedPrice))
                .salectTypography(.priceSmall)
                .foregroundColor(SalectColors.textSecondary)
                .salectEntrance(OnboardingMotion.Real.lowestRecordedPrice)
            Text(OnboardingStrings.currentExpectedPrice)
                .salectTypography(.bodySmall)
                .foregroundColor(SalectColors.textSecondary)
                .padding(.top, SalectSpacing.space4)
                .salectEntrance(OnboardingMotion.Real.currentPriceLabel)
            Text(SalectPriceFormatter.price(OnboardingSample.coat.price))
                .salectTypography(.priceMedium)
                .foregroundColor(SalectColors.textPrimary)
                .minimumScaleFactor(Self.minPriceScale)
                .salectEntrance(OnboardingMotion.Real.currentPrice)
            decreaseSignal
                .padding(.top, SalectSpacing.space6)
        }
        .lineLimit(1)
    }

    private var decreaseSignal: some View {
        HStack(spacing: SalectSpacing.space6) {
            SalectColors.accentLime
                .frame(width: SalectSpacing.space6, height: SalectSpacing.space6)
                .salectEntrance(OnboardingMotion.Real.decreaseMarker)
                .accessibilityHidden(true)
            Text(OnboardingStrings.lowerThanRecorded(SalectPriceFormatter.discountRate(OnboardingSample.discountRate)))
                .salectTypography(.bodySmallEmphasis)
                .foregroundColor(SalectColors.textPrimary)
                .salectEntrance(OnboardingMotion.Real.decreaseText)
        }
    }
}
