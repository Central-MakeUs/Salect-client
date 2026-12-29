import Shared

enum CaptureAction {
    case clickPick
    case dismissPicker
    /// 고른 캡처마다 복사본 경로나, 사진첩에서 가져오지 못한 이유를 담는다.
    case pickImages([any AppResult])
}
