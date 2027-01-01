import Shared

/// 정해 둔 결과를 돌려주고 받은 증명을 기억한다.
final class FakeAuthRepository: AuthRepository {
    private let result: any AppResult

    let users = FakeCurrentUserFlow()

    var currentUserResult: any AppResult = AppResultSuccess<CurrentUser>(data: .member)

    private(set) var currentUserRequestCount = 0

    private(set) var credentials: [SocialCredential] = []

    private(set) var signUps: [(token: String, terms: [Terms], name: String?)] = []

    func signIn(credential: SocialCredential) async throws -> any AppResult {
        credentials.append(credential)
        return result
    }

    func signUp(signUpToken: String, agreedTerms: [Terms], name: String?) async throws -> any AppResult {
        signUps.append((signUpToken, agreedTerms, name))
        return result
    }

    func restoreSession(now: KotlinInstant) async throws -> any AppResult {
        AppResultSuccess<KotlinBoolean>(data: false)
    }

    func getCurrentUser(now: KotlinInstant) async throws -> any AppResult {
        currentUserRequestCount += 1
        return currentUserResult
    }

    func observeCurrentUser() -> any Kotlinx_coroutines_coreFlow {
        users
    }

    init(result: any AppResult = AppResultSuccess<NSNull>(data: NSNull())) {
        self.result = result
    }
}
