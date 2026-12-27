import Combine
import Foundation
import Shared

@MainActor
final class CaptureViewModel: ObservableObject {
    private let readCaptureUseCase: ReadCaptureUseCase

    @Published private(set) var uiState = CaptureUiState()

    private func read(_ url: URL) async -> CaptureItem {
        let startedAt = Date()
        let result = try? await readCaptureUseCase.invoke(imagePath: url.path)
        let reading = (result as? AppResultSuccess<CaptureReading>)?.data

        // 원본 캡처를 남기지 않는다(7-1장). 사진첩의 원본은 그대로다.
        try? FileManager.default.removeItem(at: url)
        return CaptureItem(reading: reading, elapsedSeconds: Date().timeIntervalSince(startedAt))
    }

    private func readAll(_ urls: [URL]) {
        uiState.isPickerPresented = false
        if !urls.isEmpty {
            uiState.items = []
            uiState.isReading = true
            Task {
                for url in urls {
                    uiState.items.append(await read(url))
                }
                uiState.isReading = false
            }
        }
    }

    func onAction(_ action: CaptureAction) {
        switch action {
        case .clickPick:
            uiState.isPickerPresented = true
        case .dismissPicker:
            uiState.isPickerPresented = false
        case .pickImages(let urls):
            readAll(urls)
        }
    }

    init(readCaptureUseCase: ReadCaptureUseCase) {
        self.readCaptureUseCase = readCaptureUseCase
    }
}
