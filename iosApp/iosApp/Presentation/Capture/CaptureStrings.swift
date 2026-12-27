enum CaptureStrings {
    static let pick = "캡처 고르기"

    static let empty = "무신사 상품 상세 화면을 캡처해 골라 주세요."

    static let reading = "읽는 중이에요"

    static let failed = "캡처를 읽지 못했어요"

    static let name = "상품명"

    static let brand = "브랜드"

    static let salePrice = "판매가"

    static let discountRate = "표시 할인율"

    static let missing = "못 읽음"

    static let inputRequired = "입력 필요"

    static let rawText = "읽은 글자 전체"

    static func price(_ amount: Int64) -> String { "\(amount.formatted())원" }

    static func rate(_ percent: Int32) -> String { "\(percent)%" }

    static func elapsed(_ seconds: Double) -> String { String(format: "%.2f초", seconds) }
}
