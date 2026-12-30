import Combine

@MainActor
final class OnboardingViewModel: ObservableObject {
    private let eventSubject = PassthroughSubject<OnboardingEvent, Never>()
    var event: AnyPublisher<OnboardingEvent, Never> { eventSubject.eraseToAnyPublisher() }

    @Published private(set) var uiState = OnboardingUiState()

    func onAction(_ action: OnboardingAction) {
        switch action {
        case .clickNext:
            uiState.page = .select
        case .clickAddFirstItem:
            eventSubject.send(.navigateToCapture)
        case .clickSignIn:
            eventSubject.send(.presentSignInSheet)
        }
    }
}
