import Shared

/// 프리뷰와 테스트에서만 쓰는 예시 상품. 피그마 시안의 상품과 같다.
enum WishlistSample {
    static let items = [
        item(id: 5, name: "울 블렌드 싱글 코트", category: .outer, salePrice: 139_000, isPinned: true, rate: 4),
        item(id: 4, name: "레더 하프문 백", category: .bag, salePrice: 89_000, isPinned: true, rate: 0),
        item(id: 3, name: "오버핏 스웨트 후디", category: .top, salePrice: 59_000, rate: -6),
        item(id: 2, name: "캐시미어 라운드 니트", category: .top, salePrice: 6_000),
        item(id: 1, name: "벌키 울 머플러", category: .accessory, salePrice: 47_000)
    ]

    /// `items`의 후디를 고정한 상품
    static let pinnedHoodie = item(
        id: 3,
        name: "오버핏 스웨트 후디",
        category: .top,
        salePrice: 59_000,
        isPinned: true,
        rate: -6
    )

    static let list = WishlistUiState(
        items: items,
        rows: items.map { WishlistRowItem(item: $0, signal: PriceSignalPolicy().decide(item: $0)) },
        categories: WishlistListPolicy().countByCategory(items: items)
    )

    static var selecting: WishlistUiState {
        var uiState = list

        uiState.isSelecting = true
        uiState.selectedIds = [1, 2, 4]
        return uiState
    }

    private static func item(
        id: Int64,
        name: String,
        category: ProductCategory,
        salePrice: Int64,
        isPinned: Bool = false,
        rate: Int32? = nil
    ) -> WishlistItem {
        WishlistItem(
            id: id,
            name: name,
            category: category,
            salePrice: salePrice,
            couponPrice: nil,
            isPinned: isPinned,
            addedAt: KotlinInstant.companion.fromEpochSeconds(epochSeconds: id, nanosecondAdjustment: Int32(0)),
            priceComparison: PriceComparison(
                reliability: rate == nil ? .insufficient : .sufficient,
                lowestRecordedPrice: rate.map { _ in KotlinLong(value: salePrice + 100) },
                lowestRecordedOn: nil,
                realDiscountRate: rate.map { KotlinInt(value: $0) }
            )
        )
    }
}
