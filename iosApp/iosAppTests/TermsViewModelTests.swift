import Combine
import Shared
import XCTest
@testable import Salect

@MainActor
final class TermsViewModelTests: XCTestCase {
    private let service = Terms(type: "SERVICE", version: "1", title: "Service", url: "https://a.com", isRequired: true)

    private let privacy = Terms(type: "PRIVACY", version: "2", title: "Privacy", url: "javascript:1", isRequired: true)

    private let nameStore = FakeAppleNameStore()

    private var events: [TermsEvent] = []

    private var cancellables: Set<AnyCancellable> = []

    private var loadedTerms: any AppResult { AppResultSuccess<NSArray>(data: [service, privacy] as NSArray) }

    private var failure: any AppResult { AppResultFailure(error: AppErrorNetworkError(cause: nil)) }

    private func makeViewModel(
        terms: [any AppResult],
        repository: FakeAuthRepository = FakeAuthRepository(result: AppResultFailure(error: AppErrorUnknown(cause: nil)))
    ) -> TermsViewModel {
        let viewModel = TermsViewModel(
            ticket: SignUpTicket(token: "signup", name: "Kim"),
            getTermsUseCase: GetTermsUseCase(termsRepository: FakeTermsRepository(results: terms)),
            signUpUseCase: SignUpUseCase(authRepository: repository),
            termsAgreementPolicy: TermsAgreementPolicy(),
            appleNameStore: nameStore
        )

        viewModel.event.sink { [weak self] in self?.events.append($0) }.store(in: &cancellables)
        return viewModel
    }

    private func wait(_ viewModel: TermsViewModel, until condition: @escaping (TermsUiState) -> Bool) async {
        let finished = expectation(description: "uiState")

        viewModel.$uiState.first(where: condition).sink { _ in finished.fulfill() }.store(in: &cancellables)
        await fulfillment(of: [finished], timeout: 5)
        // 상태를 바꾼 직후 보내는 event까지 기다린다.
        await Task.yield()
    }

    private func makeLoadedViewModel(_ repository: FakeAuthRepository) async -> TermsViewModel {
        let viewModel = makeViewModel(terms: [loadedTerms], repository: repository)

        await wait(viewModel) { !$0.terms.isEmpty }
        return viewModel
    }

    private func signUp(_ result: any AppResult) async -> FakeAuthRepository {
        let repository = FakeAuthRepository(result: result)
        let viewModel = await makeLoadedViewModel(repository)

        viewModel.onAction(.clickAgreeAll)
        viewModel.onAction(.clickContinue)
        XCTAssertTrue(viewModel.uiState.isSigningUp)
        viewModel.onAction(.clickBack)
        XCTAssertTrue(events.isEmpty)
        await wait(viewModel) { !$0.isSigningUp }
        XCTAssertEqual(events.count, 1)
        return repository
    }

    func test_불러오지_못하면_다시_시도할_수_있다() async {
        let viewModel = makeViewModel(terms: [failure, loadedTerms])

        await wait(viewModel) { if case .failed = $0.loadState { true } else { false } }
        XCTAssertFalse(viewModel.uiState.isContinueEnabled)
        viewModel.onAction(.clickRetry)
        await wait(viewModel) { !$0.terms.isEmpty }
        XCTAssertEqual(viewModel.uiState.terms, [service, privacy])
    }

    func test_필수_약관에_모두_동의해야_계속할_수_있다() async {
        let repository = FakeAuthRepository(result: failure)
        let viewModel = await makeLoadedViewModel(repository)

        viewModel.onAction(.clickAgree(service))
        XCTAssertFalse(viewModel.uiState.isContinueEnabled)
        viewModel.onAction(.clickContinue)
        XCTAssertFalse(viewModel.uiState.isSigningUp)
        viewModel.onAction(.clickAgree(privacy))
        XCTAssertTrue(viewModel.uiState.isAllAgreed)
        XCTAssertTrue(viewModel.uiState.isContinueEnabled)
        viewModel.onAction(.clickAgreeAll)
        XCTAssertTrue(viewModel.uiState.agreedTypes.isEmpty)
        XCTAssertTrue(repository.signUps.isEmpty)
    }

    func test_가입하면_보관한_이름을_지우고_마친다() async {
        let repository = await signUp(AppResultSuccess<AnyObject>(data: nil))

        XCTAssertEqual(repository.signUps.first?.token, "signup")
        XCTAssertEqual(repository.signUps.first?.terms, [service, privacy])
        XCTAssertEqual(repository.signUps.first?.name, "Kim")
        XCTAssertEqual(nameStore.clearCount, 1)
        if case .finishSignUp = events.first {} else { XCTFail("\(events)") }
    }

    func test_연결_문제면_화면에_머물러_다시_시도하게_한다() async {
        _ = await signUp(failure)

        XCTAssertEqual(nameStore.clearCount, 0)
        if case .showFailure = events.first {} else { XCTFail("\(events)") }
    }

    func test_가입_시간이_지나면_로그인부터_다시_하게_한다() async {
        _ = await signUp(AppResultFailure(error: AppErrorUnauthorized(cause: nil)))

        if case .restartSignIn(let error) = events.first {
            XCTAssertEqual(TermsStrings.restartMessage(error), TermsStrings.signUpExpired)
        } else {
            XCTFail("\(events)")
        }
    }

    func test_약관_보기는_https_주소만_연다() async {
        let viewModel = await makeLoadedViewModel(FakeAuthRepository(result: failure))

        viewModel.onAction(.clickDetail(privacy))
        XCTAssertTrue(events.isEmpty)
        viewModel.onAction(.clickDetail(service))
        if case .openDetail(let url) = events.first {
            XCTAssertEqual(url.absoluteString, "https://a.com")
        } else {
            XCTFail("\(events)")
        }
    }
}
