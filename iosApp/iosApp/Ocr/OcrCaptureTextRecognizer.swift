import Foundation
import Shared
#if !targetEnvironment(simulator)
import MLKitTextRecognitionCommon
import MLKitTextRecognitionKorean
import MLKitVision
import UIKit
#endif

/// 캡처의 글자를 기기 안에서 읽는다. 이미지와 글자는 기기 밖으로 보내지 않는다.
///
/// ML Kit은 arm64 시뮬레이터를 지원하지 않아 시뮬레이터에서만 Fake로 바꾼다(코드패턴규칙 7-1, 12-4장).
/// Fake는 환경 변수 `FAKE_OCR_CASE`로 경우를 고르고, 없으면 부를 때마다 차례로 바꾼다.
final class OcrCaptureTextRecognizer: CaptureTextRecognizer {
#if targetEnvironment(simulator)
    private enum Sample: String, CaseIterable {
        case detail
        case likedList
        case missingName
        case missingPrice
        case failure
    }

    private var nextIndex = 0
#else
    /// ML Kit은 "HM00509KT1016"처럼 영문과 숫자가 섞인 줄을 자주 놓친다.
    /// 같은 줄을 네 번 쌓고 가로로 늘리면 읽힌다. 여러 배율을 실제 기기에서 비교해 정한 값이다.
    private static let rereadCount = 4

    private static let rereadScale = CGSize(width: 2.25, height: 1.5)

    /// 화면 배율과 상관없이 1포인트를 1픽셀로 그린다.
    private static let pixelFormat: UIGraphicsImageRendererFormat = {
        let format = UIGraphicsImageRendererFormat()

        format.scale = 1
        format.opaque = true
        return format
    }()

    private let recognizer = TextRecognizer.textRecognizer(options: KoreanTextRecognizerOptions())
#endif

#if targetEnvironment(simulator)
    private func nextSample() -> Sample {
        let fixed = ProcessInfo.processInfo.environment["FAKE_OCR_CASE"].flatMap(Sample.init(rawValue:))
        let sample = Sample.allCases[nextIndex % Sample.allCases.count]

        nextIndex += 1
        return fixed ?? sample
    }

    private func line(_ text: String, top: Int32) -> RecognizedLine {
        RecognizedLine(text: text, left: 40, top: top, right: 900, bottom: top + 44)
    }

    private func likedCell(left: Int32, number: Int) -> [RecognizedLine] {
        [("샘플 브랜드", 1439), ("샘플 셔츠 \(number)", 1498), ("30% 4\(number),900원", 1560)].map { text, top in
            RecognizedLine(text: text, left: left, top: Int32(top), right: left + 280, bottom: Int32(top) + 34)
        }
    }

    private func lines(for sample: Sample) -> [RecognizedLine] {
        let title = [line("샘플 브랜드 >", top: 1400), line("샘플 코튼 셔츠", top: 1460)]
        let header = [line("좋아요 최근 본", top: 230)]
        let price = [line("59,900원", top: 1530), line("30% 41,930원", top: 1590)]

        switch sample {
        case .detail:
            return title + price
        case .likedList:
            return header + (0..<3).flatMap { column in
                likedCell(left: Int32(column) * 393 + 36, number: column + 1)
            }
        case .missingName:
            return price
        case .missingPrice:
            return title
        case .failure:
            return []
        }
    }

    private func read(imagePath: String) async throws -> any AppResult {
        let sample = nextSample()

        if sample == .failure {
            return AppResultFailure(error: AppErrorUnknown(cause: nil))
        } else {
            return AppResultSuccess<RecognizedText>(
                data: RecognizedText(lines: lines(for: sample), imageWidth: 1179)
            )
        }
    }

    private func reread(imagePath: String, area: CaptureArea) async -> any AppResult {
        AppResultSuccess<NSArray>(data: [])
    }
#else
    private func toRecognizedLines(_ text: Text) -> [RecognizedLine] {
        text.blocks.flatMap(\.lines).map { line in
            RecognizedLine(
                text: line.text,
                left: Int32(line.frame.minX),
                top: Int32(line.frame.minY),
                right: Int32(line.frame.maxX),
                bottom: Int32(line.frame.maxY)
            )
        }
    }

    private func read(imagePath: String) async throws -> any AppResult {
        if let image = UIImage(contentsOfFile: imagePath) {
            let visionImage = VisionImage(image: image)

            visionImage.orientation = image.imageOrientation
            do {
                let text = try await recognizer.process(visionImage)

                return AppResultSuccess<RecognizedText>(
                    data: RecognizedText(
                        lines: toRecognizedLines(text),
                        imageWidth: Int32(image.size.width * image.scale)
                    )
                )
            } catch {
                return AppResultFailure(error: AppErrorUnknown(cause: KotlinThrowable(message: "\(error)")))
            }
        } else {
            return AppResultFailure(error: AppErrorNotFound(cause: nil))
        }
    }

    private func repeatedLine(in image: UIImage, area: CaptureArea) -> UIImage {
        let scale = Self.rereadScale
        let imageSize = CGSize(
            width: image.size.width * image.scale * scale.width,
            height: image.size.height * image.scale * scale.height
        )
        let lineSize = CGSize(
            width: CGFloat(area.right - area.left) * scale.width,
            height: CGFloat(area.bottom - area.top) * scale.height
        )
        let size = CGSize(width: lineSize.width, height: lineSize.height * CGFloat(Self.rereadCount))
        let line = UIGraphicsImageRenderer(size: lineSize, format: Self.pixelFormat).image { context in
            context.cgContext.interpolationQuality = .high
            image.draw(in: CGRect(
                origin: CGPoint(x: -CGFloat(area.left) * scale.width, y: -CGFloat(area.top) * scale.height),
                size: imageSize
            ))
        }

        return UIGraphicsImageRenderer(size: size, format: Self.pixelFormat).image { _ in
            (0..<Self.rereadCount).forEach { index in
                line.draw(at: CGPoint(x: 0, y: lineSize.height * CGFloat(index)))
            }
        }
    }

    private func reread(imagePath: String, area: CaptureArea) async -> any AppResult {
        if let image = UIImage(contentsOfFile: imagePath) {
            do {
                let text = try await recognizer.process(VisionImage(image: repeatedLine(in: image, area: area)))

                return AppResultSuccess<NSArray>(data: text.blocks.flatMap(\.lines).map(\.text) as NSArray)
            } catch {
                return AppResultFailure(error: AppErrorUnknown(cause: KotlinThrowable(message: "\(error)")))
            }
        } else {
            return AppResultFailure(error: AppErrorNotFound(cause: nil))
        }
    }
#endif

    func recognize(imagePath: String) async throws -> any AppResult {
        try await read(imagePath: imagePath)
    }

    func rereadLine(imagePath: String, area: CaptureArea) async throws -> any AppResult {
        await reread(imagePath: imagePath, area: area)
    }
}
