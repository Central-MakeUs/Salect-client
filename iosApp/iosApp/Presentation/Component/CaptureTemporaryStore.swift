import Foundation

/// 사진첩에서 고른 캡처의 복사본을 두는 임시 폴더. 사진첩의 원본은 건드리지 않는다.
enum CaptureTemporaryStore {
    private static let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("captures", isDirectory: true)

    static func copy(_ source: URL) -> URL? {
        let target = directory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(source.pathExtension)

        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try FileManager.default.copyItem(at: source, to: target)
            return target
        } catch {
            return nil
        }
    }

    static func remove(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
    }

    /// 읽는 도중 앱이 종료돼 남은 복사본을 지운다. 앱을 켤 때 부른다.
    static func removeAll() {
        try? FileManager.default.removeItem(at: directory)
    }
}
