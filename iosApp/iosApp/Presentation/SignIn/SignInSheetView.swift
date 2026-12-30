import SwiftUI

/// 서비스 소개 위에 뜨는 기존 계정 로그인 시트.
struct SignInSheetView: View {
    let isPresented: Bool

    let onNavigationAction: (NavigationAction) -> Void

    @StateObject private var viewModel: SignInViewModel

    @State private var toastMessage: String?

    var body: some View {
        SalectBottomSheet(isPresented: isPresented, onDismiss: { viewModel.onAction(.clickClose) }) {
            SignInSheetContentView(
                uiState: viewModel.uiState,
                onAction: viewModel.onAction
            )
            .overlay(alignment: .top) {
                SalectToast(message: $toastMessage)
                    .padding(.horizontal, SalectSpacing.layoutMargin)
                    .alignmentGuide(.top) { $0[.bottom] + SalectSpacing.space32 }
            }
        }
        .onChange(of: isPresented) { _ in toastMessage = nil }
        .onReceive(viewModel.event) { event in
            switch event {
            case .navigateBack:
                onNavigationAction(.dismissSignInSheet)
            case .finishSignIn:
                onNavigationAction(.finishSignIn)
            case .navigateToTerms(let ticket):
                onNavigationAction(.navigateToTerms(ticket))
            case .showSignInFailure(let error):
                toastMessage = SignInStrings.failure(error)
            }
        }
    }

    init(
        isPresented: Bool,
        viewModel: @autoclosure @escaping () -> SignInViewModel,
        onNavigationAction: @escaping (NavigationAction) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        self.isPresented = isPresented
        self.onNavigationAction = onNavigationAction
    }
}

private struct SignInSheetContentView: View {
    /// 시트 위 끝에서 제목까지 37pt 가운데 손잡이 자리(16pt)를 뺀 값
    private static let titleTop: CGFloat = 21

    private static let actionsTop: CGFloat = 19

    private static let bottomSpacing: CGFloat = 42

    /// 24pt 아이콘이 오른쪽 여백에 맞도록 터치 영역이 넘치는 만큼
    private static let closeInset = (SalectSpacing.sizeTouchTarget - SalectSpacing.space24) / 2

    let uiState: SignInUiState

    let onAction: (SignInAction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(SignInStrings.existingAccountTitle)
                .salectTypography(.headingSectionKR)
                .foregroundColor(SalectColors.textPrimary)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .trailing) { closeButton }
                .padding(.top, Self.titleTop)
            Text(SignInStrings.existingAccountDescription)
                .salectTypography(.bodyDefault)
                .foregroundColor(SalectColors.textSecondary)
                .padding(.top, SalectSpacing.space12)
            signInButtons
                .padding(.top, Self.actionsTop)
        }
        .padding(.horizontal, SalectSpacing.layoutMargin)
        .padding(.bottom, Self.bottomSpacing)
    }

    private var closeButton: some View {
        SalectCloseButton(label: SignInStrings.close) { onAction(.clickClose) }
        .padding(.trailing, -Self.closeInset)
    }

    private var signInButtons: some View {
        VStack(spacing: SalectSpacing.space12) {
            signInButton(SignInStrings.signInWithApple, for: .apple)
            signInButton(SignInStrings.signInWithKakao, for: .kakao)
        }
        .disabled(uiState.loadingProvider != nil)
        .salectEntrance(SignInMotion.buttons)
    }

    private func signInButton(_ title: String, for provider: SocialSignInProvider) -> some View {
        SignInButton(title: title, provider: provider, isLoading: uiState.loadingProvider == provider) {
            onAction(.clickSignIn(provider))
        }
    }
}

struct SignInSheetView_Previews: PreviewProvider {
    static var previews: some View {
        SignInSheetContentView(uiState: SignInUiState(savedProducts: []), onAction: { _ in })
        SignInSheetContentView(
            uiState: SignInUiState(savedProducts: [], loadingProvider: .apple),
            onAction: { _ in }
        )
    }
}
