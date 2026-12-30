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

    case startSelecting

    case cancelSelecting

    case toggleSelection(id: Int64)

    case toggleSelectAll

    case clickDeleteSelected
}
