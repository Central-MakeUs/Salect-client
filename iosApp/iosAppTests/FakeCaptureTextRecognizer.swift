import Shared

/// 정해 둔 결과를 부를 때마다 차례로 돌려준다.
final class FakeCaptureTextRecognizer: CaptureTextRecognizer {
    private var results: [any AppResult]

    func recognize(imagePath: String) async throws -> any AppResult {
        results.removeFirst()
    }

    func rereadLine(imagePath: String, area: CaptureArea) async throws -> any AppResult {
        AppResultSuccess<NSArray>(data: [])
    }

    init(results: [any AppResult]) {
        self.results = results
    }
}
