import PhotosUI
import Shared
import SwiftUI
import UniformTypeIdentifiers

/// `PHPickerViewController` 래퍼. 고른 이미지마다 복사본 경로나 가져오지 못한 이유를 넘긴다. 복사본은 받은 쪽이 다 쓴 뒤 지운다.
struct SalectPhotoPicker: UIViewControllerRepresentable {
    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        private let onPick: ([any AppResult]) -> Void

        private static func copyToTemporaryFile(_ provider: NSItemProvider) async -> any AppResult {
            await withCheckedContinuation { continuation in
                provider.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { url, error in
                    let cause = KotlinThrowable(message: error.map { "\($0)" })
                    let failure = AppResultFailure(error: AppErrorUnknown(cause: cause))

                    continuation.resume(returning: url.map(CaptureTemporaryStore.copy) ?? failure)
                }
            }
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            let providers = results.map(\.itemProvider)

            Task { @MainActor in
                var captures: [any AppResult] = []

                for provider in providers {
                    captures.append(await Self.copyToTemporaryFile(provider))
                }
                onPick(captures)
            }
        }

        init(onPick: @escaping ([any AppResult]) -> Void) {
            self.onPick = onPick
        }
    }

    let selectionLimit: Int

    let onPick: ([any AppResult]) -> Void

    private func makeConfiguration() -> PHPickerConfiguration {
        var configuration = PHPickerConfiguration()

        configuration.filter = .images
        configuration.selectionLimit = selectionLimit
        return configuration
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onPick: onPick)
    }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        let controller = PHPickerViewController(configuration: makeConfiguration())

        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
}
