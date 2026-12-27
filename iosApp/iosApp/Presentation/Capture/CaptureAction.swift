import Foundation

enum CaptureAction {
    case clickPick
    case dismissPicker
    /// `failedCount`는 사진첩에서 가져오지 못한 캡처 수다.
    case pickImages([URL], failedCount: Int)
}
