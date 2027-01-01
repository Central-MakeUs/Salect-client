import Foundation
import Shared

enum TermsEvent {
    case navigateBack

    case openDetail(URL)

    case finishSignUp

    /// 같은 화면에서 다시 시도할 수 있는 실패
    case showFailure

    /// 가입용 토큰을 더 쓸 수 없어 로그인부터 다시 해야 하는 실패
    case restartSignIn(AppError)
}
