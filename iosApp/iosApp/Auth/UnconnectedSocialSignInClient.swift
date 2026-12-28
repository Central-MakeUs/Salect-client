/// 로그인 API를 연동하기 전까지 쓰는 구현. 로그인된 것처럼 보이지 않도록 항상 실패를 돌려준다.
struct UnconnectedSocialSignInClient: SocialSignInClient {
    func signIn(with provider: SocialSignInProvider) async -> SocialSignInResult {
        .failure
    }
}
