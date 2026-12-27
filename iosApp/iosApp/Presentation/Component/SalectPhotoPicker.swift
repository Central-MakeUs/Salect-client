import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// `PHPickerViewController` 래퍼. 고른 이미지를 앱 임시 폴더에 복사해 넘기므로 받은 쪽이 다 쓴 뒤 지운다.
struct SalectPhotoPicker: UIViewControllerRepresentable {
    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        private let onPick: ([URL]) -> Void

        private static func copyToTemporaryFile(_ provider: NSItemProvider) async -> URL? {
            await withCheckedContinuation { continuation in
                provider.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { url, _ in
                    let copied = url.flatMap { source -> URL? in
                        let target = FileManager.default.temporaryDirectory
                            .appendingPathComponent(UUID().uuidString)
                            .appendingPathExtension(source.pathExtension)

                        return (try? FileManager.default.copyItem(at: source, to: target)) == nil ? nil : target
                    }

                    continuation.resume(returning: copied)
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
                onPick(urls)
            }
        }

        init(onPick: @escaping ([URL]) -> Void) {
            self.onPick = onPick
        }
    }

    let selectionLimit: Int

    let onPick: ([URL]) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onPick: onPick)
    }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration()

        configuration.filter = .images
        configuration.selectionLimit = selectionLimit

        let controller = PHPickerViewController(configuration: configuration)

        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
}
