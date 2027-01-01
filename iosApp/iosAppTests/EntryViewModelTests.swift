import Combine
import Shared
import XCTest
@testable import Salect

@MainActor
final class EntryViewModelTests: XCTestCase {
    private var cancellables: Set<AnyCancellable> = []

    private func event(for result: any AppResult) async -> EntryEvent? {
        let repository = FakeAuthRepository()
        let viewModel = EntryViewModel(getCurrentUserUseCase: GetCurrentUserUseCase(authRepository: repository))
        let received = expectation(description: "이동")
        var event: EntryEvent?

        repository.currentUserResult = result
        viewModel.event.sink {
            event = $0
            received.fulfill()
        }
        .store(in: &cancellables)
        viewModel.onAction(.finishSplash)
        await fulfillment(of: [received], timeout: 5)
        return event
    }

    func test_로그인이_남아_있으면_메인으로_간다() async {
        let event = await event(for: AppResultSuccess<CurrentUser>(data: .member))

        XCTAssertEqual(event, .navigateToMain)
    }

    func test_로그인하지_않았거나_확인하지_못하면_서비스_소개로_간다() async {
        let guest = await event(for: AppResultSuccess<CurrentUser>(data: .guest))
        let failure = await event(for: AppResultFailure(error: AppErrorUnknown(cause: nil)))

        XCTAssertEqual(guest, .navigateToOnboarding)
        XCTAssertEqual(failure, .navigateToOnboarding)
    }
}
