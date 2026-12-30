import Shared

enum WishlistEvent {
    case navigateToCapture

    case presentSignInSheet

    /// 메뉴에서 갈 화면이 아직 없다.
    case showMenuUnavailable

    case showPinFailure(AppError)

    case showDeleteFailure(AppError)
}
