enum SocialSignInResult {
    case success

    /// 사용자가 로그인 창을 닫았다. 오류로 보지 않는다.
    case cancelled

    case failure
}
