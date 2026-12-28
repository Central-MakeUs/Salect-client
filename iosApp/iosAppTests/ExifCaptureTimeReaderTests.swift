import ImageIO
import Shared
import UniformTypeIdentifiers
import XCTest
@testable import Salect

final class ExifCaptureTimeReaderTests: XCTestCase {
    private func capturedAt(_ exif: [CFString: Any]) throws -> String? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).png")
        let image = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { $0.fill(.init(x: 0, y: 0, width: 1, height: 1)) }
        let type = UTType.png.identifier as CFString
        let destination = try XCTUnwrap(CGImageDestinationCreateWithURL(url as CFURL, type, 1, nil))
        let reader = ExifCaptureTimeReader(timeZone: try XCTUnwrap(TimeZone(identifier: "Asia/Seoul")))

        defer { try? FileManager.default.removeItem(at: url) }
        CGImageDestinationAddImage(
            destination,
            try XCTUnwrap(image.cgImage),
            [kCGImagePropertyExifDictionary: exif] as CFDictionary
        )
        XCTAssertTrue(CGImageDestinationFinalize(destination))
        return reader.readCapturedAt(imagePath: url.path)?.description()
    }

    func test_시간대가_없으면_기기의_시간대로_본다() throws {
        XCTAssertEqual(
            try capturedAt([kCGImagePropertyExifDateTimeOriginal: "2026:12:28 08:36:05"]),
            "2026-12-27T23:36:05Z"
        )
    }

    func test_시간대가_적혀_있으면_그대로_쓴다() throws {
        XCTAssertEqual(
            try capturedAt([
                kCGImagePropertyExifDateTimeOriginal: "2026:12:28 08:36:05",
                kCGImagePropertyExifOffsetTimeOriginal: "-05:00"
            ]),
            "2026-12-28T13:36:05Z"
        )
    }

    func test_시각이_없거나_잘못되면_비운다() throws {
        XCTAssertNil(try capturedAt([:]))
        XCTAssertNil(try capturedAt([kCGImagePropertyExifDateTimeOriginal: "0000:00:00 00:00:00"]))
        XCTAssertNil(ExifCaptureTimeReader().readCapturedAt(imagePath: "/없는/파일.png"))
    }
}
