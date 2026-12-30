import Shared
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
        case .navigateToCapture:
            path.append(.capture)
        case .finishSignIn:
            // 약관 동의와 메인 화면이 생기면 연결한다.
            break
        }
    }

    private func makeCaptureViewModel() -> CaptureViewModel {
        CaptureViewModel(
            readCaptureUseCase: ReadCaptureUseCase(
                recognizer: OcrCaptureTextRecognizer(),
                timeReader: ExifCaptureTimeReader(),
                captureTextPolicy: CaptureTextPolicy(),
                rereadLinePolicy: RereadLinePolicy()
            ),
            captureCountPolicy: CaptureCountPolicy(),
            captureFileStore: CaptureTemporaryStore()
        )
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
        case .capture:
            CaptureView(viewModel: makeCaptureViewModel())
        }
    }
}
