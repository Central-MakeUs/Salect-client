import Shared
import SwiftUI

@main
struct iOSApp: App {
    var body: some Scene {
        WindowGroup {
            CaptureView(
                viewModel: CaptureViewModel(
                    readCaptureUseCase: ReadCaptureUseCase(
                        recognizer: OcrCaptureTextRecognizer(),
                        timeReader: ExifCaptureTimeReader(),
                        captureTextPolicy: CaptureTextPolicy(),
                        rereadLinePolicy: RereadLinePolicy()
                    ),
                    captureCountPolicy: CaptureCountPolicy(),
                    captureFileStore: CaptureTemporaryStore()
                )
            )
        }
    }

    init() {
        CaptureTemporaryStore.removeAll()
    }
}
