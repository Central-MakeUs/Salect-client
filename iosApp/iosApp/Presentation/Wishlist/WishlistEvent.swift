import Shared

enum WishlistEvent {
    case navigateToCapture

    case presentSignInSheet

    /// 메뉴에서 갈 화면이 아직 없다.
    case showMenuUnavailable

    /// 되돌릴 수 있으면 되돌리기 버튼을 함께 보여 준다.
    case showDeleted(count: Int, isUndoable: Bool)

    case showPinFailure(AppError)

    case showDeleteFailure(AppError)
}
