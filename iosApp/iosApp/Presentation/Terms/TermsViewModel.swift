import Combine
import Foundation
import os
import Shared

@MainActor
final class TermsViewModel: ObservableObject {
    private let ticket: SignUpTicket

    private let getTermsUseCase: GetTermsUseCase

    private let signUpUseCase: SignUpUseCase

    private let termsAgreementPolicy: TermsAgreementPolicy

    private let appleNameStore: AppleNameStore

    private let logger = Logger(subsystem: "com.salect.salect", category: "Terms")

    private let eventSubject = PassthroughSubject<TermsEvent, Never>()
    var event: AnyPublisher<TermsEvent, Never> { eventSubject.eraseToAnyPublisher() }

    @Published private(set) var uiState = TermsUiState()

    /// 토큰이나 이름은 남기지 않고 원인만 남긴다(9, 11장).
    private func logFailure(_ name: StaticString, _ error: AppError) {
        let cause = error.cause?.message ?? "-"

        logger.error("\(name, privacy: .public) 실패 \(error.code, privacy: .public): \(cause, privacy: .private)")
    }

    private func toError(_ result: any AppResult) -> AppError {
        (result as? AppResultFailure)?.error ?? AppErrorUnknown(cause: nil)
    }

    private func requestTerms() async {
        do {
            let result = try await getTermsUseCase.invoke()

            if let terms = (result as? AppResultSuccess<NSArray>)?.data as? [Terms], !terms.isEmpty {
                uiState.loadState = .loaded(terms)
            } else {
                let error = toError(result)

                // 약관 없이는 가입할 수 없어 빈 목록도 실패로 본다.
                logFailure("getTerms", error)
                uiState.loadState = .failed(error)
            }
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
        }
    }

    private func loadTerms() {
        uiState.loadState = .loading
        Task { await requestTerms() }
    }

    private func finishSignUp() {
        appleNameStore.clear()
        eventSubject.send(.finishSignUp)
    }

    private func handleSignUpFailure(_ error: AppError) {
        logFailure("signUp", error)
        eventSubject.send(error.isRetryable ? .showFailure : .restartSignIn(error))
    }

    private func requestSignUp() async {
        do {
            let result = try await signUpUseCase.invoke(
                signUpToken: ticket.token,
                agreedTerms: uiState.agreedTerms,
                name: ticket.name
            )

            uiState.isSigningUp = false
            if result is AppResultFailure {
                handleSignUpFailure(toError(result))
            } else {
                finishSignUp()
            }
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
            uiState.isSigningUp = false
        }
    }

    private func signUp() {
        if uiState.isContinueEnabled {
            uiState.isSigningUp = true
            Task { await requestSignUp() }
        }
    }

    private func updateAgreedTypes(_ types: Set<String>) {
        uiState.agreedTypes = types
        uiState.isContinueEnabled = termsAgreementPolicy.canSignUp(
            terms: uiState.terms,
            agreedTerms: uiState.agreedTerms
        )
    }

    private func toggleAll() {
        updateAgreedTypes(uiState.isAllAgreed ? [] : Set(uiState.agreementTerms.map(\.type)))
    }

    private func toggle(_ terms: Terms) {
        updateAgreedTypes(uiState.agreedTypes.symmetricDifference([terms.type]))
    }

    private func openDetail(_ terms: Terms) {
        if let url = terms.url.flatMap(URL.init(string:)), url.scheme == "https" {
            eventSubject.send(.openDetail(url))
        } else {
            logger.error("약관 주소를 열 수 없음: \(terms.type, privacy: .public)")
        }
    }

    /// 가입을 요청하는 동안에는 결과를 놓치지 않도록 아무 동작도 받지 않는다.
    func onAction(_ action: TermsAction) {
        if !uiState.isSigningUp {
            switch action {
            case .clickBack:
                eventSubject.send(.navigateBack)
            case .clickRetry:
                loadTerms()
            case .clickAgreeAll:
                toggleAll()
            case .clickAgree(let terms):
                toggle(terms)
            case .clickDetail(let terms):
                openDetail(terms)
            case .clickContinue:
                signUp()
            }
        }
    }

    init(
        ticket: SignUpTicket,
        getTermsUseCase: GetTermsUseCase,
        signUpUseCase: SignUpUseCase,
        termsAgreementPolicy: TermsAgreementPolicy,
        appleNameStore: AppleNameStore
    ) {
        self.ticket = ticket
        self.getTermsUseCase = getTermsUseCase
        self.signUpUseCase = signUpUseCase
        self.termsAgreementPolicy = termsAgreementPolicy
        self.appleNameStore = appleNameStore
        loadTerms()
    }
}
