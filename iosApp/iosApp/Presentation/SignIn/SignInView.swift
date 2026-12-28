import SwiftUI

struct SignInView: View {
    let onNavigationAction: (NavigationAction) -> Void

    @StateObject private var viewModel: SignInViewModel

    @State private var toastMessage: String?

    var body: some View {
        SignInContentView(
            uiState: viewModel.uiState,
            onAction: viewModel.onAction
        )
        .overlay(alignment: .bottom) {
            SalectToast(message: $toastMessage)
                .padding(.horizontal, SalectSpacing.layoutMargin)
                .padding(.bottom, SignInContentView.actionsHeight + SalectSpacing.space12)
        }
        .onReceive(viewModel.event) { event in
            switch event {
            case .navigateBack:
                onNavigationAction(.navigateBack)
            case .finishSignIn:
                onNavigationAction(.finishSignIn)
            case .showSignInFailure:
                toastMessage = SignInStrings.signInFailure
            }
        }
    }

    init(
        viewModel: @autoclosure @escaping () -> SignInViewModel,
        onNavigationAction: @escaping (NavigationAction) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        self.onNavigationAction = onNavigationAction
    }
}

private struct SignInContentView: View {
    static let actionsHeight = SalectSpacing.sizeActionHeight * 2 + SalectSpacing.space12 + SignInLayout.bottomSpacing

    let uiState: SignInUiState

    let onAction: (SignInAction) -> Void

    var body: some View {
        GeometryReader { proxy in
            let layout = SignInLayout(availableHeight: proxy.size.height)
            let width = proxy.size.width - SalectSpacing.layoutMargin * 2

            VStack(spacing: 0) {
                if layout.isScrollRequired {
                    ScrollView {
                        content(width: width, layout: layout)
                    }
                } else {
                    content(width: width, layout: layout)
                    Spacer(minLength: 0)
                }
                signInButtons
            }
            .padding(.horizontal, SalectSpacing.layoutMargin)
        }
        .overlay(alignment: .topTrailing) { closeButton }
        .background(SalectColors.bgDefault.ignoresSafeArea())
    }

    private var closeButton: some View {
        Button {
            onAction(.clickClose)
        } label: {
            Image("IconClose")
                .foregroundColor(SalectColors.iconPrimary)
                .frame(width: SalectSpacing.sizeTouchTarget, height: SalectSpacing.sizeTouchTarget)
                .contentShape(Rectangle())
        }
        .padding(.top, SalectSpacing.space4)
        .padding(.trailing, SalectSpacing.space8)
        .accessibilityLabel(SignInStrings.close)
    }

    private var signInButtons: some View {
        VStack(spacing: SalectSpacing.space12) {
            signInButton(for: .apple)
            signInButton(for: .kakao)
        }
        .disabled(uiState.loadingProvider != nil)
        .padding(.bottom, SignInLayout.bottomSpacing)
        .salectEntrance(SignInMotion.buttons)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: SalectSpacing.space8) {
            SalectColors.borderDefault
                .frame(height: 1)
                .padding(.bottom, SalectSpacing.space4)
            Text(SignInStrings.syncBenefit)
                .salectTypography(.bodySmall)
            Text(SignInStrings.alertBenefit)
                .salectTypography(.bodySmall)
        }
        .foregroundColor(SalectColors.textPrimary)
    }

    private var savedProductsHeader: some View {
        HStack {
            Text(SignInStrings.savedProducts)
                .salectTypography(.bodySmallEmphasis)
                .foregroundColor(SalectColors.textSecondary)
            Spacer()
            Text(SignInStrings.count(uiState.savedProducts.count))
                .salectTypography(.priceXS)
                .foregroundColor(SalectColors.textPrimary)
                .accessibilityLabel(SignInStrings.countLabel(uiState.savedProducts.count))
        }
        .accessibilityElement(children: .combine)
    }

    private func signInButton(for provider: SocialSignInProvider) -> some View {
        SignInButton(provider: provider, isLoading: uiState.loadingProvider == provider) {
            onAction(.clickSignIn(provider))
        }
    }

    private func content(width: CGFloat, layout: SignInLayout) -> some View {
        VStack(alignment: .leading, spacing: SignInLayout.sectionSpacing) {
            Text(SignInStrings.title)
                .salectTypography(.headingScreenKR)
                .foregroundColor(SalectColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: SalectSpacing.space12) {
                if !uiState.savedProducts.isEmpty {
                    savedProductsHeader
                    SignInGalleryView(products: uiState.savedProducts, width: width, height: layout.galleryHeight)
                }
                benefits
            }
        }
        .padding(.top, SignInLayout.titleTop)
        .frame(maxWidth: .infinity, alignment: .leading)
        .salectEntrance(SignInMotion.content)
    }
}

struct SignInView_Previews: PreviewProvider {
    private static let products = ["1", "2", "3", "4", "5", "6"].map { SignInProduct(id: $0, imageState: .loading) }

    static var previews: some View {
        SignInContentView(uiState: SignInUiState(savedProducts: products), onAction: { _ in })
        SignInContentView(uiState: SignInUiState(savedProducts: []), onAction: { _ in })
        SignInContentView(
            uiState: SignInUiState(savedProducts: products, loadingProvider: .kakao),
            onAction: { _ in }
        )
    }
}
