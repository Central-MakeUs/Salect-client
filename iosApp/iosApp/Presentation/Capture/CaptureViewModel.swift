import Combine
import Foundation
import os
import Shared

@MainActor
final class CaptureViewModel: ObservableObject {
    private let readCaptureUseCase: ReadCaptureUseCase

    private let captureCountPolicy: CaptureCountPolicy

    private let captureFileStore: any CaptureFileStore

    private let logger = Logger(subsystem: "com.salect.salect", category: "Capture")

    private let eventSubject = PassthroughSubject<CaptureEvent, Never>()
    var event: AnyPublisher<CaptureEvent, Never> { eventSubject.eraseToAnyPublisher() }

    @Published private(set) var uiState: CaptureUiState

    /// 원인만 남기고 캡처에서 읽은 글자는 로그에 남기지 않는다(11, 15장).
    private func log(_ error: AppError) {
        let cause = error.cause?.message ?? "-"

        logger.error("캡처 읽기 실패 \(error.code, privacy: .public): \(cause, privacy: .private)")
    }

    private func toFailure(_ result: any AppResult) -> CaptureItem.Result {
        let error = (result as? AppResultFailure)?.error ?? AppErrorUnknown(cause: nil)

        log(error)
        return .failure(error)
    }

    private func toItemResult(_ result: any AppResult) -> CaptureItem.Result {
        if let reading = (result as? AppResultSuccess<CaptureReading>)?.data {
            return .success(
                products: reading.products.map(CaptureItem.Product.init(value:)),
                text: reading.text,
                capturedAt: reading.capturedAt.map { Date(timeIntervalSince1970: TimeInterval($0.epochSeconds)) }
            )
        } else {
            return toFailure(result)
        }
    }

    /// 취소되면 nil을 돌려준다. 어떤 경우에도 복사한 캡처는 지운다(7-1장).
    private func read(_ path: String) async -> CaptureItem? {
        let startedAt = Date()

        defer { captureFileStore.remove(imagePath: path) }
        do {
            let result = try await readCaptureUseCase.invoke(imagePath: path)

            return CaptureItem(result: toItemResult(result), elapsedSeconds: Date().timeIntervalSince(startedAt))
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
            return nil
        }
    }

    private func copiedPath(_ capture: any AppResult) -> String? {
        (capture as? AppResultSuccess<NSString>)?.data as String?
    }

    private func makeItem(_ capture: any AppResult) async -> CaptureItem? {
        if let path = copiedPath(capture) {
            return await read(path)
        } else {
            return CaptureItem(result: toFailure(capture), elapsedSeconds: 0)
        }
    }

    private func executeRead(_ captures: [any AppResult]) async {
        var failedCount = 0

        for capture in captures {
            if let item = await makeItem(capture) {
                uiState.items.append(item)
                if case .failure = item.result {
                    failedCount += 1
                }
            }
        }
        uiState.isReading = false
        if failedCount > 0 {
            eventSubject.send(.showReadFailure(count: failedCount))
        }
    }

    private func startReading(_ captures: [any AppResult]) {
        uiState.isPickerPresented = false
        if captureCountPolicy.validate(count: Int32(captures.count)) is AppResultSuccess<KotlinInt> {
            uiState.items = []
            uiState.isReading = true
            Task { await executeRead(captures) }
        } else if !captures.isEmpty {
            captures.compactMap(copiedPath).forEach(captureFileStore.remove(imagePath:))
            eventSubject.send(.showTooManyImages(limit: uiState.maxImageCount))
        }
    }

    func onAction(_ action: CaptureAction) {
        switch action {
        case .clickPick:
            uiState.isPickerPresented = true
        case .dismissPicker:
            uiState.isPickerPresented = false
        case .pickImages(let captures):
            startReading(captures)
        }
    }

    init(
        readCaptureUseCase: ReadCaptureUseCase,
        captureCountPolicy: CaptureCountPolicy,
        captureFileStore: any CaptureFileStore
    ) {
        self.readCaptureUseCase = readCaptureUseCase
        self.captureCountPolicy = captureCountPolicy
        self.captureFileStore = captureFileStore
        uiState = CaptureUiState(maxImageCount: Int(captureCountPolicy.maxCount))
    }
}
