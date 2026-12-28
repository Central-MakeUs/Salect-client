import Combine

@MainActor
final class SignInViewModel: ObservableObject {
    private let signInClient: SocialSignInClient

    private let eventSubject = PassthroughSubject<SignInEvent, Never>()
    var event: AnyPublisher<SignInEvent, Never> { eventSubject.eraseToAnyPublisher() }

    @Published private(set) var uiState: SignInUiState

    private func signIn(with provider: SocialSignInProvider) {
        if uiState.loadingProvider == nil {
            uiState.loadingProvider = provider
            Task { await executeSignIn(with: provider) }
        }
    }

    private func executeSignIn(with provider: SocialSignInProvider) async {
        let result = await signInClient.signIn(with: provider)

        uiState.loadingProvider = nil
        switch result {
        case .success:
            eventSubject.send(.finishSignIn)
        case .cancelled:
            // 취소는 오류가 아니므로 문구 없이 화면에 머문다.
            break
        case .failure:
            eventSubject.send(.showSignInFailure)
        }
    }

    func onAction(_ action: SignInAction) {
        switch action {
        case .clickClose:
            eventSubject.send(.navigateBack)
        case .clickSignIn(let provider):
            signIn(with: provider)
        }
    }

    init(savedProducts: [SignInProduct], signInClient: SocialSignInClient) {
        self.signInClient = signInClient
        self.uiState = SignInUiState(savedProducts: savedProducts)
    }
}
