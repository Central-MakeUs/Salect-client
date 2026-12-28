import SwiftUI

/// 간편 가입 버튼. 진행 중이면 문구 자리에 로딩을 보여 준다.
struct SignInButton: View {
    private static let logoSize: CGFloat = 24

    private static let appleSymbolSize: CGFloat = 20

    let provider: SocialSignInProvider

    let isLoading: Bool

    let onClick: () -> Void

    private var title: String {
        switch provider {
        case .apple: SignInStrings.startWithApple
        case .kakao: SignInStrings.startWithKakao
        }
    }

    private var foreground: Color {
        switch provider {
        case .apple: SalectColors.textInverse
        case .kakao: SalectColors.textPrimary
        }
    }

    private var background: Color {
        switch provider {
        case .apple: SalectColors.bgInverse
        case .kakao: SalectColors.providerKakaoBg
        }
    }

    var body: some View {
        Button(action: onClick) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(foreground)
                } else {
                    Text(title)
                        .salectTypography(.bodyEmphasis)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: SalectSpacing.sizeActionHeight)
            .overlay(alignment: .leading) {
                logo
                    .frame(width: Self.logoSize, height: Self.logoSize)
                    .padding(.leading, SalectSpacing.space20)
            }
            .foregroundColor(foreground)
            .background(background)
            .cornerRadius(SalectSpacing.radiusButton)
        }
        .accessibilityLabel(title)
        .accessibilityValue(isLoading ? SignInStrings.loading : "")
    }

    @ViewBuilder
    private var logo: some View {
        switch provider {
        case .apple:
            Image(systemName: "applelogo")
                .font(.system(size: Self.appleSymbolSize))
        case .kakao:
            Image("LogoKakao")
        }
    }
}
