import Shared

/// 화면이 요청하는 이동. 화면은 네비게이션 상태를 직접 바꾸지 않고 이 값만 보낸다.
enum NavigationAction {
    case navigateToOnboarding

    case navigateToMain

    case navigateToCapture

    case navigateToSignIn

    /// 서비스 소개 위에 기존 계정 로그인 시트를 띄운다.
    case presentSignInSheet

    case dismissSignInSheet

    /// 신규 회원을 약관 동의로 보낸다.
    case navigateToTerms(SignUpTicket)

    /// 기존 회원이 로그인을 마쳤다.
    case finishSignIn

    /// 신규 회원이 가입과 로그인을 마쳤다.
    case finishSignUp

    /// 가입을 이어 갈 수 없어 로그인부터 다시 하게 한다.
    case restartSignIn(AppError)

    case navigateBack
}
