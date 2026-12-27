import Combine
import Foundation
import os
import Shared

@MainActor
final class CaptureViewModel: ObservableObject {
    private let readCaptureUseCase: ReadCaptureUseCase

    private let logger = Logger(subsystem: "com.salect.salect", category: "Capture")

    private let eventSubject = PassthroughSubject<CaptureEvent, Never>()
    var event: AnyPublisher<CaptureEvent, Never> { eventSubject.eraseToAnyPublisher() }

    @Published private(set) var uiState = CaptureUiState()

    /// 원인만 남기고 캡처에서 읽은 글자는 로그에 남기지 않는다(11, 15장).
    private func log(_ error: AppError) {
        let cause = error.cause?.message ?? "-"

        logger.error("캡처 읽기 실패 \(error.code, privacy: .public): \(cause, privacy: .private)")
    }

    private func toItemResult(_ result: any AppResult) -> CaptureItem.Result {
        if let reading = (result as? AppResultSuccess<CaptureReading>)?.data {
            return .success(products: reading.products.map(CaptureItem.Product.init(value:)), text: reading.text)
        } else {
            let error = (result as? AppResultFailure)?.error ?? AppErrorUnknown(cause: nil)

            log(error)
            return .failure(error)
        }
    }

    /// 취소되면 nil을 돌려준다. 어떤 경우에도 복사한 캡처는 지운다(7-1장).
    private func read(_ url: URL) async -> CaptureItem? {
        let startedAt = Date()

        defer { CaptureTemporaryStore.remove(url) }
        do {
            let result = try await readCaptureUseCase.invoke(imagePath: url.path)

            return CaptureItem(result: toItemResult(result), elapsedSeconds: Date().timeIntervalSince(startedAt))
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
            return nil
        }
    }

    private func executeRead(_ urls: [URL], failedCount: Int) async {
        var totalFailedCount = failedCount

        for url in urls {
            if let item = await read(url) {
                uiState.items.append(item)
                if case .failure = item.result {
                    totalFailedCount += 1
                }
            }
        }
        uiState.isReading = false
        if totalFailedCount > 0 {
            eventSubject.send(.showReadFailure(count: totalFailedCount))
        }
    }

    private func startReading(_ urls: [URL], failedCount: Int) {
        uiState.isPickerPresented = false
        if !urls.isEmpty || failedCount > 0 {
            uiState.items = []
            uiState.isReading = true
            Task { await executeRead(urls, failedCount: failedCount) }
        }
    }

    func onAction(_ action: CaptureAction) {
        switch action {
        case .clickPick:
            uiState.isPickerPresented = true
        case .dismissPicker:
            uiState.isPickerPresented = false
        case .pickImages(let urls, let failedCount):
            startReading(urls, failedCount: failedCount)
        }
    }

    init(readCaptureUseCase: ReadCaptureUseCase) {
        self.readCaptureUseCase = readCaptureUseCase
    }
}
