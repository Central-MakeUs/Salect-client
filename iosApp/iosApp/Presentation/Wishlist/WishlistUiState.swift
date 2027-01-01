import Shared

struct WishlistUiState {
    /// 서버에서 받은 전체 상품
    var items: [WishlistItem] = []

    /// 고른 분류와 순서를 적용해 화면에 보여 줄 상품
    var rows: [WishlistRowItem] = []

    var categories: [WishlistCategoryCount] = []

    /// nil이면 전체 분류
    var selectedCategory: ProductCategory?

    var isPinnedOnly = false

    var sort = WishlistSort.recentlyAdded

    var isLoading = false

    /// 목록을 받지 못한 이유
    var error: AppError?

    var isSelecting = false

    var selectedIds: Set<Int64> = []

    /// 삭제할 수 있는지 확인하거나 지우는 중
    var isDeleting = false

    /// 확인 팝업에 보여 줄 내용. nil이면 팝업을 띄우지 않는다.
    var deletion: WishlistDeletion?

    /// 기기에 저장한 상품 사진. 아직 읽지 않은 상품은 없다.
    var images: [Int64: SalectProductImageState] = [:]

    var pinnedCount: Int { items.filter(\.isPinned).count }

    var isAllSelected: Bool { !rows.isEmpty && selectedIds.count == rows.count }
}
