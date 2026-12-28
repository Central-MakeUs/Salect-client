import SwiftUI

struct AppRootView: View {
    @State private var root = Route.entry

    @State private var path: [Route] = []

    var body: some View {
        NavigationStackCompat(path: $path) {
            destination(for: root)
        } destination: { route in
            destination(for: route)
        }
    }

    private func navigate(_ action: NavigationAction) {
        switch action {
        case .navigateToOnboarding:
            root = .onboarding
        case .navigateToSignIn:
            path.append(.signIn)
        case .navigateBack:
            _ = path.popLast()
        case .navigateToCapture, .finishSignIn:
            // 담기, 약관 동의, 메인 화면이 생기면 연결한다.
            break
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
                viewModel: SignInViewModel(
                    savedProducts: [],
                    signInClient: UnconnectedSocialSignInClient()
                ),
                onNavigationAction: navigate
            )
        }
    }
}
