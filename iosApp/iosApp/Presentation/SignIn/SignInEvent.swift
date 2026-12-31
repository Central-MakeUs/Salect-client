import Shared

enum SignInEvent {
    case navigateBack

    case finishSignIn

    /// 가입하지 않은 계정으로 로그인했다. 약관에 동의하면 가입한다.
    case navigateToTerms(SignUpTicket)

    case showSignInFailure(AppError)
}
