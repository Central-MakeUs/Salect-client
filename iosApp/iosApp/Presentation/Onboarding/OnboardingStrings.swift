enum OnboardingStrings {
    // MARK: - REAL

    static let realKeyword = "REAL"

    static let realTitle = "할인율보다,\n실제로 내린 가격."

    static let realDescription = "기록된 최저가와 지금 가격을 비교해요."

    static let comparisonExample = "가격 비교 예시"

    static let lowestRecordedPrice = "기록된 최저가"

    static let currentExpectedPrice = "현재 예상가"

    static let next = "다음"

    // MARK: - SELECT

    static let selectKeyword = "SELECT"

    static let selectTitle = "한정된 예산,\n더 좋은 조합."

    static let selectDescription = "쿠폰과 등급 할인까지 반영해 계산해요."

    static let coat = "울 싱글 코트"

    static let knit = "캐시미어 니트"

    static let bag = "크레센트 백"

    static let won = "원"

    static let addFirstItem = "첫 상품 담아 보기"

    static let signIn = "이미 계정이 있나요? 로그인"

    static func lowerThanRecorded(_ rate: String) -> String { "\(rate) 낮아요" }

    static func expectedPaymentAmount(itemCount: Int) -> String { "상품 \(itemCount)개 예상 결제액" }

    static func remainingBudget(_ price: String) -> String { "\(price) 남아요" }

    static func budget(_ price: String) -> String { "예산 \(price)" }

    static func progress(current: Int, total: Int) -> String { "\(total)장 중 \(current)장" }
}
