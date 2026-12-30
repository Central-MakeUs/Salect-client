import Shared

enum SignInEvent {
    case navigateBack

    case finishSignIn

    /// 가입하지 않은 계정으로 로그인했다.
    case showSignUpRequired

    case showSignInFailure(AppError)
}
