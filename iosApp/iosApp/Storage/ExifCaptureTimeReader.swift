import Foundation
import ImageIO
import Shared

/// 캡처 파일의 EXIF에서 촬영 시각을 읽는다.
///
/// iOS 스크린샷에는 시간대 없이 "2026:12:28 12:36:00"처럼 기기의 시계만 적힌다.
/// 시간대가 적혀 있으면 그대로 쓰고, 없으면 지금 기기의 시간대에서 찍었다고 본다.
/// 캡처한 뒤 시간대가 다른 곳으로 옮겼으면 그만큼 어긋난다.
final class ExifCaptureTimeReader: CaptureTimeReader {
    private let timeZone: TimeZone

    private func exif(at path: String) -> [CFString: Any]? {
        let url = URL(fileURLWithPath: path) as CFURL
        let properties = CGImageSourceCreateWithURL(url, nil).flatMap { CGImageSourceCopyPropertiesAtIndex($0, 0, nil) }

        return (properties as? [CFString: Any])?[kCGImagePropertyExifDictionary] as? [CFString: Any]
    }

    private func date(from text: String, format: String) -> Date? {
        let formatter = DateFormatter()

        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = format
        return formatter.date(from: text)
    }

    private func capturedDate(at path: String) -> Date? {
        let exif = exif(at: path)
        let offset = exif?[kCGImagePropertyExifOffsetTimeOriginal] as? String

        return (exif?[kCGImagePropertyExifDateTimeOriginal] as? String).flatMap { text in
            offset.flatMap { date(from: text + $0, format: "yyyy:MM:dd HH:mm:ssxxx") }
                ?? date(from: text, format: "yyyy:MM:dd HH:mm:ss")
        }
    }

    func readCapturedAt(imagePath: String) -> KotlinInstant? {
        capturedDate(at: imagePath).map {
            KotlinInstant.companion.fromEpochSeconds(
                epochSeconds: Int64($0.timeIntervalSince1970),
                nanosecondAdjustment: Int32(0)
            )
        }
    }

    init(timeZone: TimeZone = .current) {
        self.timeZone = timeZone
    }
}
