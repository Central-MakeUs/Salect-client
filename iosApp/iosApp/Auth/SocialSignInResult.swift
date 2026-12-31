import Shared

enum SocialSignInResult {
    /// `name`은 소셜 계정이 이름을 준 때만 있다.
    case success(SocialCredential, name: String?)

    /// 사용자가 로그인 창을 닫았다. 오류로 보지 않는다.
    case cancelled

    case failure(AppError)
}
