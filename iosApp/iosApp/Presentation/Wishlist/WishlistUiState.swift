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

    var isDeleting = false

    var pinnedCount: Int { items.filter(\.isPinned).count }

    var isAllSelected: Bool { !rows.isEmpty && selectedIds.count == rows.count }
}
