import SwiftUI

struct AppRootView: View {
    let container: AppContainer

    @State private var root = Route.entry

    @State private var path: [Route] = []

    @State private var isSignInSheetPresented = false

    @State private var toastMessage: String?

    /// 로그인 시트부터 약관 동의까지 이어지는 동안. 메인 화면은 이 값으로 로그인을 그만둔 것을 안다.
    private var isAuthenticating: Bool {
        isSignInSheetPresented || path.contains { route in
            if case .terms = route {
                return true
            } else {
                return route == .signIn
            }
        }
    }

    /// 메인 화면에서는 안내가 하단 바를 가리지 않게 띄운다.
    private var toastBottom: CGFloat {
        root == .main && path.isEmpty ? SalectTabBar.height + SalectSpacing.space12 : SalectSpacing.space12
    }

    var body: some View {
        NavigationStackCompat(path: $path) {
            destination(for: root)
        } destination: { route in
            destination(for: route)
        }
        .overlay {
            SignInSheetView(
                isPresented: isSignInSheetPresented,
                viewModel: container.makeSignInViewModel(),
                onNavigationAction: navigate
            )
        }
        .overlay(alignment: .bottom) {
            SalectToast(message: $toastMessage)
                .padding(.horizontal, SalectSpacing.layoutMargin)
                .padding(.bottom, toastBottom)
        }
    }

    /// 서비스 소개에는 로그인 링크가 있어, 로그인한 뒤에는 메인으로 옮긴다.
    private func finishAuthentication(message: String) {
        isSignInSheetPresented = false
        path = []
        root = .main
        toastMessage = message
    }

    private func navigate(_ action: NavigationAction) {
        switch action {
        case .navigateToOnboarding:
            root = .onboarding
        case .navigateToMain:
            root = .main
        case .navigateToSignIn:
            path.append(.signIn)
        case .navigateBack:
            _ = path.popLast()
        case .navigateToCapture:
            path.append(.capture)
        case .presentSignInSheet:
            isSignInSheetPresented = true
        case .dismissSignInSheet:
            isSignInSheetPresented = false
        case .navigateToTerms(let ticket):
            isSignInSheetPresented = false
            path.append(.terms(ticket))
        case .finishSignIn:
            finishAuthentication(message: SignInStrings.signInSuccess)
        case .finishSignUp:
            finishAuthentication(message: TermsStrings.signUpSuccess)
        case .restartSignIn(let error):
            _ = path.popLast()
            toastMessage = TermsStrings.restartMessage(error)
        }
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .entry:
            EntryView(
                viewModel: container.makeEntryViewModel(),
                onNavigationAction: navigate
            )
        case .onboarding:
            OnboardingView(
                viewModel: OnboardingViewModel(),
                onNavigationAction: navigate
            )
        case .signIn:
            SignInView(
                viewModel: container.makeSignInViewModel(),
                onNavigationAction: navigate
            )
        case .terms(let ticket):
            TermsView(
                viewModel: container.makeTermsViewModel(ticket: ticket),
                onNavigationAction: navigate
            )
        case .main:
            MainView(
                container: container,
                isAuthenticating: isAuthenticating,
                onNavigationAction: navigate
            )
        case .capture:
            CaptureView(viewModel: container.makeCaptureViewModel())
        }
    }
}
