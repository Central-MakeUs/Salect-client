enum CaptureStrings {
    static let pick = "캡처 고르기"

    static let empty = "무신사 상품 상세나 좋아요 목록 화면을 캡처해 골라 주세요."

    static let reading = "읽는 중이에요"

    static let failed = "캡처를 읽지 못했어요"

    static let noProduct = "상품을 찾지 못했어요"

    static let name = "상품명"

    static let brand = "브랜드"

    static let salePrice = "판매가"

    static let discountRate = "표시 할인율"

    static let noDiscount = "표시 없음"

    static let missing = "못 읽음"

    static let inputRequired = "입력 필요"

    static let rawText = "읽은 글자 전체"

    static func summary(count: Int, seconds: Double) -> String {
        "상품 \(count)개 · \(String(format: "%.2f초", seconds))"
    }

    static func price(_ amount: Int64) -> String { "\(amount.formatted())원" }

    static func rate(_ percent: Int32) -> String { "\(percent)%" }
}
