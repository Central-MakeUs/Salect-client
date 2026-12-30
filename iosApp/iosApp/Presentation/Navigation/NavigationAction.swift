/// 화면이 요청하는 이동. 화면은 네비게이션 상태를 직접 바꾸지 않고 이 값만 보낸다.
enum NavigationAction {
    case navigateToOnboarding

    case navigateToCapture

    case navigateToSignIn

    /// 서비스 소개 위에 기존 계정 로그인 시트를 띄운다.
    case presentSignInSheet

    case dismissSignInSheet

    /// 로그인을 마친 뒤의 이동. 신규 회원은 약관 동의로, 기존 회원은 메인으로 이어진다.
    case finishSignIn

    case navigateBack
}
