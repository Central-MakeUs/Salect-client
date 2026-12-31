/// 고른 수단에 맞는 SDK 구현을 부른다.
struct DefaultSocialSignInClient: SocialSignInClient {
    let appleClient: AppleSignInClient

    let kakaoClient: KakaoSignInClient

    func requestCredential(from provider: SocialSignInProvider) async -> SocialSignInResult {
        switch provider {
        case .apple: await appleClient.requestCredential()
        case .kakao: await kakaoClient.requestCredential()
        }
    }
}
