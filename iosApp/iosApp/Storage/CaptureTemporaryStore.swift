import Foundation
import os
import Shared

/// 사진첩에서 고른 캡처의 복사본을 두는 임시 폴더. 사진첩의 원본은 건드리지 않는다.
final class CaptureTemporaryStore: CaptureFileStore {
    private static let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("captures", isDirectory: true)

    private static let logger = Logger(subsystem: "com.salect.salect", category: "CaptureTemporaryStore")

    private static func removeItem(at url: URL) {
        do {
            try FileManager.default.removeItem(at: url)
        } catch {
            logger.error("임시 캡처 삭제 실패: \(error, privacy: .private)")
        }
    }

    /// 성공하면 복사본의 경로를 담는다.
    static func copy(_ source: URL) -> any AppResult {
        let target = directory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(source.pathExtension)

        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try FileManager.default.copyItem(at: source, to: target)
            return AppResultSuccess<NSString>(data: target.path as NSString)
        } catch {
            return AppResultFailure(error: AppErrorUnknown(cause: KotlinThrowable(message: "\(error)")))
        }
    }

    /// 읽는 도중 앱이 종료돼 남은 복사본을 지운다. 앱을 켤 때 부른다.
    static func removeAll() {
        if FileManager.default.fileExists(atPath: directory.path) {
            removeItem(at: directory)
        }
    }

    func remove(imagePath: String) {
        Self.removeItem(at: URL(fileURLWithPath: imagePath))
    }
}
