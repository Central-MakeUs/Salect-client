import Shared

/// 목록 한 줄에 보여 줄 상품과 가격 판단.
struct WishlistRowItem: Identifiable {
    let item: WishlistItem

    let signal: PriceSignal

    var id: Int64 { item.id }
}
