import Combine
import os
import Shared

/// 간편 가입 화면과 기존 계정 로그인 시트가 함께 쓴다. 두 화면은 같은 버튼으로 로그인하고 문구만 다르다(9장).
@MainActor
final class SignInViewModel: ObservableObject {
    private let signInClient: SocialSignInClient

    private let signInUseCase: SignInUseCase

    private let logger = Logger(subsystem: "com.salect.salect", category: "SignIn")

    private let eventSubject = PassthroughSubject<SignInEvent, Never>()
    var event: AnyPublisher<SignInEvent, Never> { eventSubject.eraseToAnyPublisher() }

    @Published private(set) var uiState: SignInUiState

    /// 토큰이나 이름은 남기지 않고 원인만 남긴다(9, 11장).
    private func toFailure(_ error: AppError) -> SignInEvent {
        let cause = error.cause?.message ?? "-"

        logger.error("로그인 실패 \(error.code, privacy: .public): \(cause, privacy: .private)")
        return .showSignInFailure(error)
    }

    private func toEvent(_ result: any AppResult, name: String?) -> SignInEvent {
        switch (result as? AppResultSuccess<AnyObject>)?.data {
        case is SignInResultSignedIn:
            return .finishSignIn
        case let required as SignInResultSignUpRequired:
            return .navigateToTerms(SignUpTicket(token: required.signUpToken, name: name))
        default:
            return toFailure((result as? AppResultFailure)?.error ?? AppErrorUnknown(cause: nil))
        }
    }

    /// 취소되면 nil을 돌려준다.
    private func requestSignIn(with credential: SocialCredential, name: String?) async -> SignInEvent? {
        do {
            return toEvent(try await signInUseCase.invoke(credential: credential), name: name)
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
            return nil
        }
    }

    private func executeSignIn(with provider: SocialSignInProvider) async {
        let event: SignInEvent?

        switch await signInClient.requestCredential(from: provider) {
        case .success(let credential, let name):
            event = await requestSignIn(with: credential, name: name)
        case .cancelled:
            // 취소는 오류가 아니므로 문구 없이 화면에 머문다.
            event = nil
        case .failure(let error):
            event = toFailure(error)
        }
        uiState.loadingProvider = nil
        if let event = event {
            eventSubject.send(event)
        }
    }

    /// 진행 중에 닫으면 로그인은 됐는데 화면이 모르는 일이 생기므로, 끝날 때까지 닫지 않는다.
    private func close() {
        if uiState.loadingProvider == nil {
            eventSubject.send(.navigateBack)
        }
    }

    private func signIn(with provider: SocialSignInProvider) {
        if uiState.loadingProvider == nil {
            uiState.loadingProvider = provider
            Task { await executeSignIn(with: provider) }
        }
    }

    func onAction(_ action: SignInAction) {
        switch action {
        case .clickClose:
            close()
        case .clickSignIn(let provider):
            signIn(with: provider)
        }
    }

    init(savedProducts: [SignInProduct], signInClient: SocialSignInClient, signInUseCase: SignInUseCase) {
        self.signInClient = signInClient
        self.signInUseCase = signInUseCase
        self.uiState = SignInUiState(savedProducts: savedProducts)
    }
}
