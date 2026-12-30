/// 소셜 SDK로 로그인해 서버에 보낼 증명을 받는다. 그 뒤의 서버 로그인은 `shared`의 `SignInUseCase`가 한다.
@MainActor
protocol SocialSignInClient {
    func requestCredential(from provider: SocialSignInProvider) async -> SocialSignInResult
}
