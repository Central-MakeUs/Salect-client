import SwiftUI

/// 피그마 `Editorial state`. 그림과 큰 영문 제목으로 빈 화면과 연결 끊김을 알리고, 아래에 할 일을 둔다.
struct SalectEditorialState: View {
    /// 머리말 아래에서 그림까지의 거리
    private static let top: CGFloat = 66

    private static let brandMarkSize: CGFloat = 11

    /// 영문 제목이 두 줄일 때 줄 사이를 좁히는 만큼
    private static let headlineOverlap: CGFloat = -17

    let headlines: [String]

    let title: String

    let description: String

    let buttonTitle: String

    let isOffline: Bool

    let onClick: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SalectStackIllustration(isOffline: isOffline)
                .padding(.leading, SalectSpacing.space4)
                .padding(.top, Self.top)
            headline
                .padding(.top, SalectSpacing.space16)
            Text(title)
                .salectTypography(.headingSectionKR)
                .foregroundColor(SalectColors.textPrimary)
                .padding(.top, SalectSpacing.space16)
            Text(description)
                .salectTypography(.bodyDefault)
                .foregroundColor(SalectColors.textSecondary)
                .padding(.top, SalectSpacing.space8)
            Spacer(minLength: SalectSpacing.space16)
            SalectActionButton(title: buttonTitle, onClick: onClick)
        }
        .padding(.horizontal, SalectSpacing.layoutMargin)
        .padding(.bottom, SalectSpacing.space20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: Self.headlineOverlap) {
            ForEach(headlines, id: \.self) { line in
                HStack(alignment: .lastTextBaseline, spacing: SalectSpacing.space10) {
                    Text(line)
                        .salectTypography(.displayBrandXL)
                        .foregroundColor(SalectColors.textPrimary)
                    if line == headlines.last {
                        SalectColors.accentLime
                            .frame(width: Self.brandMarkSize, height: Self.brandMarkSize)
                    }
                }
            }
        }
        // 바로 아래 한글 제목이 같은 뜻을 읽어 준다.
        .accessibilityHidden(true)
    }
}
