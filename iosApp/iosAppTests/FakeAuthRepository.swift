import Shared

/// 정해 둔 결과를 돌려주고 받은 증명을 기억한다.
final class FakeAuthRepository: AuthRepository {
    private let result: any AppResult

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

    init(result: any AppResult) {
        self.result = result
    }
}
