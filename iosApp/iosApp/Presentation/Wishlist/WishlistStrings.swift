import Shared

enum WishlistStrings {
    static let title = "My Select"

    // MARK: - 머리말

    static let add = "상품 담기"

    static let menu = "메뉴"

    static let menuUnavailable = "메뉴는 아직 준비 중이에요."

    static let allCategories = "전체"

    static let pinnedOnly = "고정 상품"

    static let sort = "정렬"

    static let select = "선택"

    static let selectAll = "전체 선택"

    static let deselectAll = "전체 해제"

    static let cancel = "취소"

    // MARK: - 상품

    static let pin = "고정하기"

    static let unpin = "고정 풀기"

    static let delete = "삭제"

    static let loading = "위시리스트를 불러오는 중"

    // MARK: - 선택 삭제

    static let confirmDelete = "삭제하기"

    static let combination = "조합"

    static let deleteNote = "저장한 조합에 든 상품은 조합에서도 빠지고, 조합을 다시 계산해요"

    // MARK: - 빈 상태와 실패

    static let emptyTitle = "아직 담은 상품이 없어요"

    static let emptyHeadlines = ["Nothing", "saved"]

    static let emptyDescription = "마음에 드는 상품을 캡처해 담고\n가격 변화를 확인해 보세요."

    static let emptyButton = "상품 담기"

    static let noPinnedTitle = "고정한 상품이 없어요"

    static let noPinnedDescription = "핀을 눌러 꼭 살 상품을 고정해 보세요."

    static let signInTitle = "로그인이 필요해요"

    static let signInDescription = "로그인하면 담은 상품을 볼 수 있어요."

    static let signInButton = "로그인"

    static let failureTitle = "위시리스트를 불러오지 못했어요"

    static let retryButton = "다시 시도"

    static let offlineHeadlines = ["Offline"]

    static let offlineTitle = "인터넷에 연결되지 않았어요"

    static let offlineDescription = "연결 상태를 확인한 후\n다시 시도해 주세요."

    static let offlineButton = "다시 시도하기"

    static let unknownFailure = "잠시 후 다시 시도해 주세요."

    static let permanentFailure = "지금은 목록을 볼 수 없어요."

    private static let pinFailureTitle = "고정 상태를 바꾸지 못했어요."

    private static let deleteFailureTitle = "상품을 삭제하지 못했어요."

    private static func actionFailure(_ message: String, _ error: AppError) -> String {
        error.isRetryable ? "\(message) \(unknownFailure)" : message
    }

    /// 분류 탭에서는 소품을 짧게 쓴다.
    private static func tabName(_ category: ProductCategory) -> String {
        category == .accessory ? "소품" : categoryName(category)
    }

    private static func combinationKindName(_ kind: CombinationKind) -> String {
        switch kind {
        case .maxDiscount: return "최대 할인"
        case .maxItems: return "최다 구매"
        case .maxVariety: return "최다 종류"
        case .pinnedOnly: return "고정 상품"
        default: return "내가 만든 조합"
        }
    }

    static func failureDescription(_ error: AppError) -> String {
        error.isRetryable ? unknownFailure : permanentFailure
    }

    static func pinFailure(_ error: AppError) -> String { actionFailure(pinFailureTitle, error) }

    static func deleteFailure(_ error: AppError) -> String { actionFailure(deleteFailureTitle, error) }

    static func deleted(_ count: Int) -> String {
        count == 1 ? "상품을 삭제했어요." : "상품 \(count)개를 삭제했어요."
    }

    static func deletionTitle(_ deletion: WishlistDeletion) -> String {
        deletion.itemIds.count == 1 ? "위시리스트에서 삭제할까요?" : "\(deletion.itemIds.count)개 상품을 삭제할까요?"
    }

    static func deletionDescription(_ deletion: WishlistDeletion) -> String {
        let isSingle = deletion.itemIds.count == 1
        let removedCount = deletion.removedCombinationCount

        if removedCount == 0 {
            return isSingle ? "저장한 조합에서도 빠져요." : "아래 상품은 저장한 조합에서도 빠져요."
        } else if deletion.hasRemainingCombination {
            return "저장한 조합 \(removedCount)개가 함께 삭제돼요.\n\(isSingle ? "이" : "아래") 상품도 다른 조합에서 빠져요."
        } else {
            return isSingle && removedCount == 1
                ? "이 조합에 남는 상품이 없어서 조합도 함께 삭제돼요."
                : "저장한 조합 \(removedCount)개가 함께 삭제돼요."
        }
    }

    static func deletionMore(_ count: Int) -> String { "외 \(count)개 상품도 저장한 조합에서 빠져요." }

    static func combinationName(_ affected: WishlistDeletionItem) -> String {
        let name = combinationKindName(affected.combinationKind)

        return affected.otherCombinationCount == 0 ? name : "\(name) 외 \(affected.otherCombinationCount)개"
    }

    static func selectedCount(_ count: Int) -> String { "\(count)개 선택" }

    static func deleteSelected(_ count: Int) -> String { "\(count)개 삭제하기" }

    static func categoryTab(_ category: ProductCategory?, count: Int) -> String {
        "\(category.map(tabName) ?? allCategories) \(count)"
    }

    static func categoryName(_ category: ProductCategory) -> String {
        switch category {
        case .outer: return "아우터"
        case .top: return "상의"
        case .pants: return "바지"
        case .dressSkirt: return "원피스·스커트"
        case .shoes: return "신발"
        case .bag: return "가방"
        case .accessory: return "패션 소품"
        default: return "기타"
        }
    }

    static func sortName(_ sort: WishlistSort) -> String {
        switch sort {
        case .highestDiscount: return "할인율 높은 순"
        case .lowestPrice: return "낮은 가격 순"
        default: return "최근 담은 순"
        }
    }

    /// `discountRate`는 서버가 준 실제 할인율. 비싸면 음수라 부호를 떼고 보여 준다.
    static func signal(_ signal: PriceSignal, discountRate: Int32) -> String {
        let rate = SalectPriceFormatter.discountRate(abs(discountRate))

        switch signal {
        case .lower: return "기록된 최저가보다 \(rate) 낮아요"
        case .lowest: return "기록된 가격 중 가장 낮아요"
        case .similar: return "기록된 최저가와 거의 같아요"
        case .higher: return "기록된 최저가보다 \(rate) 비싸요"
        default: return "가격 기록 부족"
        }
    }
}
