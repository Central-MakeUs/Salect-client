/// 하단 바의 탭. 순서와 노출 여부는 여기서만 정한다(3-3장). [담기]는 탭이 아니라 동작이라 넣지 않는다.
enum MainTab {
    case home

    case wishlist

    case combination

    case purchaseHistory

    /// [담기] 왼쪽에 두는 탭
    static let leading: [MainTab] = [.home, .wishlist]

    /// [담기] 오른쪽에 두는 탭. 구매 기록은 출시할 때 `.purchaseHistory`를 넣어 보이게 한다.
    static let trailing: [MainTab] = [.combination]

    var title: String {
        switch self {
        case .home:
            return MainStrings.home
        case .wishlist:
            return MainStrings.wishlist
        case .combination:
            return MainStrings.combination
        case .purchaseHistory:
            return MainStrings.purchaseHistory
        }
    }

    var iconName: String {
        switch self {
        case .home:
            return "IconTabHome"
        case .wishlist:
            return "IconTabWishlist"
        case .combination:
            return "IconTabCombination"
        case .purchaseHistory:
            return "IconTabPurchaseHistory"
        }
    }
}
