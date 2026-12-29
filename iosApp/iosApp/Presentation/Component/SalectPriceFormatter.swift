import Foundation

/// 가격과 할인율 표시 형식. 화면에서 문자열을 직접 조립하지 않고 이 포매터를 쓴다(12-3장).
enum SalectPriceFormatter {
    private static let numberStyle = IntegerFormatStyle<Int64>.number.locale(Locale(identifier: "ko_KR"))

    static func price(_ amount: Int64) -> String { "\(amount.formatted(numberStyle))원" }

    static func discountRate(_ percent: Int32) -> String { "\(percent)%" }
}
