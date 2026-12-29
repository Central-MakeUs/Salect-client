import Combine
import Shared
import XCTest
@testable import Salect

@MainActor
final class CaptureViewModelTests: XCTestCase {
    private var events: [CaptureEvent] = []

    private var cancellables: Set<AnyCancellable> = []

    private func makeViewModel(_ results: [any AppResult]) -> CaptureViewModel {
        let viewModel = CaptureViewModel(
            readCaptureUseCase: ReadCaptureUseCase(
                recognizer: FakeCaptureTextRecognizer(results: results),
                timeReader: ExifCaptureTimeReader(),
                captureTextPolicy: CaptureTextPolicy(),
                rereadLinePolicy: RereadLinePolicy()
            ),
            captureCountPolicy: CaptureCountPolicy(),
            captureFileStore: CaptureTemporaryStore()
        )

        viewModel.event.sink { [weak self] in self?.events.append($0) }.store(in: &cancellables)
        return viewModel
    }

    private func makeCapture() throws -> String {
        let source = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).png")

        try Data([0]).write(to: source)
        defer { try? FileManager.default.removeItem(at: source) }
        return try XCTUnwrap((CaptureTemporaryStore.copy(source) as? AppResultSuccess<NSString>)?.data as? String)
    }

    private func picked(_ paths: String...) -> [any AppResult] {
        paths.map { AppResultSuccess<NSString>(data: $0 as NSString) }
    }

    private func isRemoved(_ path: String) -> Bool { !FileManager.default.fileExists(atPath: path) }

    private func waitUntilRead(_ viewModel: CaptureViewModel) async {
        let finished = expectation(description: "읽기 끝")

        viewModel.$uiState.first { !$0.isReading }.sink { _ in finished.fulfill() }.store(in: &cancellables)
        await fulfillment(of: [finished], timeout: 5)
        // 상태를 바꾼 직후 보내는 event까지 기다린다.
        await Task.yield()
    }

    private func success(_ text: String) -> any AppResult {
        let line = RecognizedLine(text: text, left: 40, top: 1500, right: 400, bottom: 1540)

        return AppResultSuccess<RecognizedText>(data: RecognizedText(lines: [line], imageWidth: 1179))
    }

    func test_캡처를_읽으면_로딩을_거쳐_상품을_보여_준다() async throws {
        let viewModel = makeViewModel([success("30% 41,930원")])
        let path = try makeCapture()

        XCTAssertFalse(viewModel.uiState.isReading)
        viewModel.onAction(.pickImages(picked(path)))
        XCTAssertTrue(viewModel.uiState.isReading)
        await waitUntilRead(viewModel)

        if case .success(let products, _, _) = viewModel.uiState.items.first?.result {
            XCTAssertEqual(products.map { $0.value.salePrice?.int64Value }, [41_930])
        } else {
            XCTFail("성공이어야 한다")
        }
        XCTAssertEqual(events, [])
        XCTAssertTrue(isRemoved(path))
    }

    func test_일부가_실패해도_나머지를_읽고_실패한_수를_알린다() async throws {
        let failure = AppResultFailure(error: AppErrorNotFound(cause: nil))
        let viewModel = makeViewModel([failure, success("59,900원")])
        let paths = [try makeCapture(), try makeCapture()]

        viewModel.onAction(.pickImages(picked(paths[0], paths[1]) + [failure]))
        await waitUntilRead(viewModel)

        XCTAssertEqual(viewModel.uiState.items.count, 3)
        if case .failure(let error) = viewModel.uiState.items.first?.result {
            XCTAssertEqual(error.code, "NOT_FOUND")
            XCTAssertFalse(error.isRetryable)
        } else {
            XCTFail("실패여야 한다")
        }
        XCTAssertEqual(events, [.showReadFailure(count: 2)])
        XCTAssertTrue(paths.allSatisfy(isRemoved))
    }

    func test_모두_가져오지_못하면_빈_상태가_아니라_실패를_보여_준다() async {
        let viewModel = makeViewModel([])
        let failure = AppResultFailure(error: AppErrorUnknown(cause: nil))

        viewModel.onAction(.pickImages([failure, failure]))
        await waitUntilRead(viewModel)

        XCTAssertEqual(viewModel.uiState.items.count, 2)
        XCTAssertEqual(events, [.showReadFailure(count: 2)])
    }

    func test_열_장을_넘기면_읽지_않고_복사본을_지운다() throws {
        let viewModel = makeViewModel([])
        let failure = AppResultFailure(error: AppErrorUnknown(cause: nil))
        let path = try makeCapture()

        viewModel.onAction(.pickImages(picked(path) + Array(repeating: failure, count: 10)))

        XCTAssertFalse(viewModel.uiState.isReading)
        XCTAssertEqual(events, [.showTooManyImages(limit: 10)])
        XCTAssertTrue(isRemoved(path))
    }

    func test_아무것도_고르지_않으면_그대로_둔다() {
        let viewModel = makeViewModel([])

        viewModel.onAction(.clickPick)
        XCTAssertTrue(viewModel.uiState.isPickerPresented)
        viewModel.onAction(.pickImages([]))
        XCTAssertFalse(viewModel.uiState.isPickerPresented)
        XCTAssertFalse(viewModel.uiState.isReading)
        XCTAssertTrue(viewModel.uiState.items.isEmpty)
    }

    func test_남은_임시_캡처를_모두_지운다() throws {
        let path = try makeCapture()

        XCTAssertFalse(isRemoved(path))
        CaptureTemporaryStore.removeAll()
        XCTAssertTrue(isRemoved(path))
    }

    func test_가격은_천_단위로_끊어_표시한다() {
        XCTAssertEqual(SalectPriceFormatter.price(1_259_000), "1,259,000원")
        XCTAssertEqual(SalectPriceFormatter.discountRate(30), "30%")
    }
}
