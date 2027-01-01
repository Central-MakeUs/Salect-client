import Shared

enum WishlistAction {
    case clickRetry

    case clickSignIn

    case clickCapture

    case clickMenu

    /// nil이면 전체 분류
    case selectCategory(ProductCategory?)

    case togglePinnedOnly

    case selectSort(WishlistSort)

    case clickPin(id: Int64)

    case clickDelete(id: Int64)

    /// 조합에서도 빠진다는 확인 팝업에서 삭제를 골랐다.
    case confirmDelete

    case cancelDelete

    case clickUndoDelete

    /// 상품이 화면에 나타났다. 기기에 저장한 사진을 읽는다.
    case showItem(id: Int64)

    /// 앱이 화면에서 사라진다.
    case enterBackground

    /// 로그인 시트나 가입 화면이 닫혔다. 로그인하지 않고 닫았을 수도 있다.
    case finishAuthenticating

    case startSelecting

    case cancelSelecting

    case toggleSelection(id: Int64)

    case toggleSelectAll

    case clickDeleteSelected
}
