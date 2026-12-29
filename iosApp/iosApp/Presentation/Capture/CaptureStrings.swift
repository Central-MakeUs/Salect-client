enum CaptureStrings {
    static let pick = "캡처 고르기"

    static let empty = "무신사 상품 상세나 좋아요 목록 화면을 캡처해 골라 주세요."

    static let reading = "읽는 중이에요"

    static let failed = "읽을 수 없는 캡처예요"

    static let failedRetryable = "캡처를 읽지 못했어요. 다시 골라 주세요."

    static let confirm = "확인"

    static let noProduct = "상품을 찾지 못했어요"

    static let name = "상품명"

    static let brand = "브랜드"

    static let salePrice = "판매가"

    static let displayedDiscountRate = "표시 할인율"

    static let capturedAt = "캡처한 시각"

    static let noCapturedAt = "알 수 없음"

    static let noDiscount = "표시 없음"

    static let missing = "못 읽음"

    static let partial = "(일부만 읽음)"

    static let inputRequired = "입력 필요"

    static let rawText = "읽은 글자 전체"

    static func summary(count: Int, seconds: Double) -> String {
        "상품 \(count)개 · \(String(format: "%.2f초", seconds))"
    }

    static func readFailure(count: Int) -> String { "캡처 \(count)장을 읽지 못했어요" }

    static func tooManyImages(limit: Int) -> String { "한 번에 \(limit)장까지 고를 수 있어요" }
}
