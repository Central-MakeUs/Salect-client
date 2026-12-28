/// 간편 가입 화면과 실제 로그인을 잇는 자리.
/// 로그인 API를 연동할 때 소셜 SDK로 ID 토큰을 받고 `shared`의 로그인 UseCase를 부르는 구현을 넣는다.
protocol SocialSignInClient {
    func signIn(with provider: SocialSignInProvider) async -> SocialSignInResult
}
