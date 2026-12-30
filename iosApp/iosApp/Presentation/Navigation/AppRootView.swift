import SwiftUI

struct AppRootView: View {
    let container: AppContainer

    @State private var root = Route.entry

    @State private var path: [Route] = []

    @State private var isSignInSheetPresented = false

    @State private var toastMessage: String?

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
                .padding(.bottom, SalectSpacing.space12)
        }
    }

    /// 메인 화면이 생기면 그리로 옮긴다. 그 전까지는 처음 화면으로 돌아가 알리기만 한다.
    private func finishAuthentication(message: String) {
        isSignInSheetPresented = false
        path = []
        toastMessage = message
    }

    private func navigate(_ action: NavigationAction) {
        switch action {
        case .navigateToOnboarding:
            root = .onboarding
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
            EntryView(onNavigationAction: navigate)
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
        case .capture:
            CaptureView(viewModel: container.makeCaptureViewModel())
        }
    }
}
