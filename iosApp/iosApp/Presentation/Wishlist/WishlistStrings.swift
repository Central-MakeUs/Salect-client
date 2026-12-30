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

    static let deleteNote = "저장한 조합에 든 상품은 조합에서도 빠지고, 조합을 다시 계산해요"

    // MARK: - 빈 상태와 실패

    static let emptyTitle = "아직 담은 상품이 없어요"

    static let emptyDescription = "무신사 화면을 캡처해 상품을 담아 보세요."

    static let emptyButton = "상품 담아 보기"

    static let noPinnedTitle = "고정한 상품이 없어요"

    static let noPinnedDescription = "핀을 눌러 꼭 살 상품을 고정해 보세요."

    static let signInTitle = "로그인이 필요해요"

    static let signInDescription = "로그인하면 담은 상품을 볼 수 있어요."

    static let signInButton = "로그인"

    static let failureTitle = "위시리스트를 불러오지 못했어요"

    static let retryButton = "다시 시도"

    static let connectionFailure = "연결이 원활하지 않아요. 잠시 후 다시 시도해 주세요."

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

    static func failureDescription(_ error: AppError) -> String {
        if error is AppErrorNetworkError {
            return connectionFailure
        } else {
            return error.isRetryable ? unknownFailure : permanentFailure
        }
    }

    static func pinFailure(_ error: AppError) -> String { actionFailure(pinFailureTitle, error) }

    static func deleteFailure(_ error: AppError) -> String { actionFailure(deleteFailureTitle, error) }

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
