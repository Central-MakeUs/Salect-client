import Combine
import Shared
import XCTest
@testable import Salect

@MainActor
final class SignInViewModelTests: XCTestCase {
    private let credential = SocialCredential(provider: .kakao, idToken: "id-token", nonce: "nonce")

    private var events: [SignInEvent] = []

    private var cancellables: Set<AnyCancellable> = []

    private func makeViewModel(_ result: SocialSignInResult, _ repository: FakeAuthRepository) -> SignInViewModel {
        let viewModel = SignInViewModel(
            savedProducts: [],
            signInClient: FakeSocialSignInClient(result: result),
            signInUseCase: SignInUseCase(authRepository: repository)
        )

        viewModel.event.sink { [weak self] in self?.events.append($0) }.store(in: &cancellables)
        return viewModel
    }

    private func signIn(_ viewModel: SignInViewModel) async {
        let finished = expectation(description: "uiState")

        viewModel.onAction(.clickSignIn(.kakao))
        XCTAssertEqual(viewModel.uiState.loadingProvider, .kakao)
        viewModel.$uiState.first { $0.loadingProvider == nil }.sink { _ in finished.fulfill() }.store(in: &cancellables)
        await fulfillment(of: [finished], timeout: 5)
        // 상태를 바꾼 직후 보내는 event까지 기다린다.
        await Task.yield()
    }

    func test_기존_회원이면_로딩을_거쳐_로그인을_마친다() async {
        let repository = FakeAuthRepository(
            result: AppResultSuccess<SignInResultSignedIn>(data: SignInResultSignedIn.shared)
        )

        await signIn(makeViewModel(.success(credential, name: "Kim"), repository))

        XCTAssertEqual(repository.credentials, [credential])
        XCTAssertEqual(events.count, 1)
        if case .finishSignIn = events.first {} else { XCTFail("\(events)") }
    }

    func test_가입하지_않은_계정이면_가입용_토큰과_이름을_들고_약관으로_간다() async {
        let required = SignInResultSignUpRequired(signUpToken: "signup")
        let repository = FakeAuthRepository(result: AppResultSuccess<SignInResultSignUpRequired>(data: required))

        await signIn(makeViewModel(.success(credential, name: "Kim"), repository))

        XCTAssertEqual(events.count, 1)
        if case .navigateToTerms(let ticket) = events.first {
            XCTAssertEqual(ticket, SignUpTicket(token: "signup", name: "Kim"))
        } else {
            XCTFail("\(events)")
        }
    }

    func test_서버_로그인에_실패하면_오류를_알린다() async {
        let repository = FakeAuthRepository(result: AppResultFailure(error: AppErrorNetworkError(cause: nil)))

        await signIn(makeViewModel(.success(credential, name: "Kim"), repository))

        if case .showSignInFailure(let error) = events.first {
            XCTAssertEqual(error.code, "NETWORK_ERROR")
            XCTAssertEqual(SignInStrings.failure(error), SignInStrings.connectionFailure)
        } else {
            XCTFail("\(events)")
        }
    }

    func test_소셜_로그인을_취소하면_서버를_부르지_않고_머문다() async {
        let repository = FakeAuthRepository(result: AppResultFailure(error: AppErrorUnknown(cause: nil)))

        await signIn(makeViewModel(.cancelled, repository))

        XCTAssertTrue(repository.credentials.isEmpty)
        XCTAssertTrue(events.isEmpty)
    }

    func test_소셜_로그인에_실패하면_서버를_부르지_않고_알린다() async {
        let repository = FakeAuthRepository(result: AppResultFailure(error: AppErrorUnknown(cause: nil)))

        await signIn(makeViewModel(.failure(AppErrorUnknown(cause: nil)), repository))

        XCTAssertTrue(repository.credentials.isEmpty)
        if case .showSignInFailure = events.first {} else { XCTFail("\(events)") }
    }

    func test_로그인하는_동안에는_닫지_않는다() async {
        let viewModel = makeViewModel(
            .cancelled,
            FakeAuthRepository(result: AppResultFailure(error: AppErrorUnknown(cause: nil)))
        )

        viewModel.onAction(.clickSignIn(.kakao))
        viewModel.onAction(.clickClose)
        XCTAssertTrue(events.isEmpty)

        await signIn(viewModel)
        viewModel.onAction(.clickClose)
        XCTAssertEqual(events.count, 1)
    }
}
