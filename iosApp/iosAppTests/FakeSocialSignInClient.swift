@testable import Salect

struct FakeSocialSignInClient: SocialSignInClient {
    let result: SocialSignInResult

    func requestCredential(from provider: SocialSignInProvider) async -> SocialSignInResult { result }
}
