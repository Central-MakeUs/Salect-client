import Combine
import Foundation
import os
import Shared

/// 기기에 로그인이 남아 있으면 메인으로, 아니면 서비스 소개로 보낸다.
@MainActor
final class EntryViewModel: ObservableObject {
    private let getCurrentUserUseCase: GetCurrentUserUseCase

    private let logger = Logger(subsystem: "com.salect.salect", category: "Entry")

    private let eventSubject = PassthroughSubject<EntryEvent, Never>()
    var event: AnyPublisher<EntryEvent, Never> { eventSubject.eraseToAnyPublisher() }

    @Published private(set) var uiState = EntryUiState()

    private func executeFinishSplash() async {
        do {
            let result = try await getCurrentUserUseCase.invoke(now: .now)

            if let failure = result as? AppResultFailure {
                logger.error("로그인 확인 실패 \(failure.error.code, privacy: .public)")
            }
            eventSubject.send(
                (result as? AppResultSuccess<CurrentUser>)?.data == .member ? .navigateToMain : .navigateToOnboarding
            )
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
        }
    }

    func onAction(_ action: EntryAction) {
        switch action {
        case .finishSplash:
            Task { await executeFinishSplash() }
        }
    }

    init(getCurrentUserUseCase: GetCurrentUserUseCase) {
        self.getCurrentUserUseCase = getCurrentUserUseCase
    }
}
