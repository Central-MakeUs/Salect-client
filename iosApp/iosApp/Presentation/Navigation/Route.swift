/// 앱의 라우트. 이름은 Android와 같게 유지한다(3-3장).
enum Route: Hashable {
    case entry

    case onboarding

    case signIn

    case main

    case terms(SignUpTicket)

    case capture
}
