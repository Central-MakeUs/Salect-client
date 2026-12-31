struct SignInUiState {
    /// 담은 순서대로
    let savedProducts: [SignInProduct]

    /// 로그인을 진행 중인 수단. nil이면 진행 중이 아니다.
    var loadingProvider: SocialSignInProvider?
}
