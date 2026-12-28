import Foundation

/// 날짜와 시각 표시 형식. 기기의 시간대로 보여 준다.
enum SalectDateTimeFormatter {
    private static let style = Date.FormatStyle(date: .numeric, time: .standard, locale: Locale(identifier: "ko_KR"))

    static func dateTime(_ date: Date) -> String { date.formatted(style) }
}
