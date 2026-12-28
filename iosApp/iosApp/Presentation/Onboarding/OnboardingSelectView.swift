import SwiftUI

/// SELECT 장면의 그림. 상품 세 개와 예산 사용량을 보여 준다.
struct OnboardingSelectView: View {
    /// 상품 사진을 뺀 나머지 높이
    private static let textHeight: CGFloat = 184

    let width: CGFloat

    let height: CGFloat

    @Environment(\.accessibilityReduceMotion) private var isReduceMotionEnabled

    @State private var isMeterRevealed = false

    private var columnWidth: CGFloat {
        (width - SalectSpacing.layoutGutter3up * 2) / 3
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            items
            SalectColors.borderDefault
                .frame(height: 1)
                .padding(.top, SalectSpacing.space20)
                .salectEntrance(OnboardingMotion.Select.divider)
            payment
                .padding(.top, SalectSpacing.space10)
            meter
                .padding(.top, SalectSpacing.space8)
            Text(OnboardingStrings.budget(SalectPriceFormatter.price(OnboardingSample.budget)))
                .salectTypography(.captionDefault)
                .foregroundColor(SalectColors.textSecondary)
                .padding(.top, SalectSpacing.space4)
                .salectEntrance(OnboardingMotion.Select.budget)
        }
        .lineLimit(1)
        .frame(height: height, alignment: .top)
    }

    private var items: some View {
        HStack(alignment: .top, spacing: SalectSpacing.layoutGutter3up) {
            ForEach(OnboardingSample.items) { item in
                VStack(alignment: .leading, spacing: 0) {
                    SalectProductImage(state: OnboardingSample.imageState(named: item.imageName))
                        .frame(height: height - Self.textHeight)
                    Text(item.name)
                        .salectTypography(.captionEmphasis)
                        .padding(.top, SalectSpacing.space4)
                    Text(SalectPriceFormatter.price(item.price))
                        .salectTypography(.priceXS)
                        .padding(.top, SalectSpacing.space4)
                }
                .foregroundColor(SalectColors.textPrimary)
                .frame(width: columnWidth)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var payment: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(OnboardingStrings.expectedPaymentAmount(itemCount: OnboardingSample.items.count))
                .salectTypography(.captionDefault)
                .foregroundColor(SalectColors.textSecondary)
                .salectEntrance(OnboardingMotion.Select.paymentLabel)
            HStack(alignment: .lastTextBaseline, spacing: SalectSpacing.space6) {
                Text(SalectPriceFormatter.amount(OnboardingSample.expectedPaymentAmount))
                    .salectTypography(.priceLarge)
                Text(OnboardingStrings.won)
                    .salectTypography(.bodyEmphasis)
            }
            .foregroundColor(SalectColors.textPrimary)
            .salectEntrance(OnboardingMotion.Select.paymentAmount)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(SalectPriceFormatter.price(OnboardingSample.expectedPaymentAmount))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .trailing) {
            remainingBudget
                .padding(.top, SalectSpacing.space8)
        }
    }

    private var remainingBudget: some View {
        Text(OnboardingStrings.remainingBudget(SalectPriceFormatter.price(OnboardingSample.remainingBudget)))
            .salectTypography(.bodySmallEmphasis)
            .foregroundColor(SalectColors.textPrimary)
            .padding(.horizontal, SalectSpacing.space8)
            .padding(.vertical, SalectSpacing.space4)
            .frame(minWidth: columnWidth)
            .background(SalectColors.accentLime)
            .salectEntrance(OnboardingMotion.Select.remainingBudget)
    }

    private var meter: some View {
        SalectBudgetMeter(usedRatio: OnboardingSample.usedBudgetRatio)
            .mask(alignment: .leading) {
                Rectangle()
                    .frame(width: isMeterRevealed || isReduceMotionEnabled ? width : 1)
            }
            .animation(OnboardingMotion.Select.meterReveal.animation, value: isMeterRevealed)
            .salectEntrance(OnboardingMotion.Select.meter)
            .onAppear { isMeterRevealed = true }
    }
}
