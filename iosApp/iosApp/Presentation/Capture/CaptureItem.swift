import Foundation
import Shared

struct CaptureItem: Identifiable {
    let id = UUID()

    /// 읽기에 실패하면 nil이다.
    let reading: CaptureReading?

    let elapsedSeconds: Double
}
