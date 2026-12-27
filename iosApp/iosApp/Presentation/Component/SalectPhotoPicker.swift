import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// `PHPickerViewController` 래퍼. 고른 이미지의 복사본과 가져오지 못한 수를 넘긴다. 복사본은 받은 쪽이 다 쓴 뒤 지운다.
struct SalectPhotoPicker: UIViewControllerRepresentable {
    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        private let onPick: ([URL], Int) -> Void

        private static func copyToTemporaryFile(_ provider: NSItemProvider) async -> URL? {
            await withCheckedContinuation { continuation in
                provider.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { url, _ in
                    continuation.resume(returning: url.flatMap(CaptureTemporaryStore.copy))
                }
            }
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            let providers = results.map(\.itemProvider)

            Task { @MainActor in
                var urls: [URL] = []

                for provider in providers {
                    if let url = await Self.copyToTemporaryFile(provider) {
                        urls.append(url)
                    }
                }
                onPick(urls, providers.count - urls.count)
            }
        }

        init(onPick: @escaping ([URL], Int) -> Void) {
            self.onPick = onPick
        }
    }

    let selectionLimit: Int

    let onPick: ([URL], Int) -> Void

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
