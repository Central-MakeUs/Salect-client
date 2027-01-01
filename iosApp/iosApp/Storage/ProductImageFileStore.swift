import ImageIO
import os
import Shared
import UIKit

/// 상품 사진을 앱 폴더에 상품마다 한 파일로 둔다.
final class ProductImageFileStore: ProductImageStore {
    /// 상세 화면에서 크게 보여 줄 수 있는 크기(px)
    private static let maxSavedLength: CGFloat = 1080

    /// 목록의 사진(72x90pt)을 3배 화면에서 또렷하게 보여 줄 크기(px)
    private static let maxLoadedLength = 270

    private static let compressionQuality: CGFloat = 0.85

    private static let logger = Logger(subsystem: "com.salect.salect", category: "ProductImageFileStore")

    private let directory: URL

    private func url(itemId: Int64) -> URL {
        directory.appendingPathComponent("\(itemId)").appendingPathExtension("jpg")
    }

    private func resized(_ image: UIImage) -> UIImage {
        let width = image.size.width * image.scale
        let height = image.size.height * image.scale
        let ratio = min(Self.maxSavedLength / max(width, height), 1)
        let size = CGSize(width: (width * ratio).rounded(), height: (height * ratio).rounded())
        let format = UIGraphicsImageRendererFormat()

        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }

    /// 사진은 기기에만 두기로 해서 iCloud 백업에서도 뺀다.
    private func prepareDirectory() throws {
        var target = directory
        var values = URLResourceValues()

        values.isExcludedFromBackup = true
        try FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
        try target.setResourceValues(values)
    }

    func save(_ image: UIImage, itemId: Int64) async -> any AppResult {
        do {
            try prepareDirectory()
            if let data = resized(image).jpegData(compressionQuality: Self.compressionQuality) {
                try data.write(to: url(itemId: itemId), options: .atomic)
                return AppResultSuccess<NSNull>(data: NSNull())
            } else {
                return AppResultFailure(error: AppErrorUnknown(cause: KotlinThrowable(message: "JPEG 변환 실패")))
            }
        } catch {
            return AppResultFailure(error: AppErrorUnknown(cause: KotlinThrowable(message: "\(error)")))
        }
    }

    func load(itemId: Int64) async -> UIImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: Self.maxLoadedLength
        ]

        return CGImageSourceCreateWithURL(url(itemId: itemId) as CFURL, nil)
            .flatMap { CGImageSourceCreateThumbnailAtIndex($0, 0, options as CFDictionary) }
            .map { UIImage(cgImage: $0) }
    }

    func remove(itemIds: [Int64]) async {
        for url in itemIds.map(url) where FileManager.default.fileExists(atPath: url.path) {
            do {
                try FileManager.default.removeItem(at: url)
            } catch {
                Self.logger.error("상품 사진 삭제 실패: \(error, privacy: .private)")
            }
        }
    }

    init(directory: URL = URL.applicationSupport.appendingPathComponent("ProductImages", isDirectory: true)) {
        self.directory = directory
    }
}

private extension URL {
    static var applicationSupport: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    }
}
