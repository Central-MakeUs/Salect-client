enum CaptureEvent: Equatable {
    /// 고른 캡처 중 일부나 전부를 읽지 못했다.
    case showReadFailure(count: Int)
    /// 한 번에 받을 수 있는 장수를 넘겼다.
    case showTooManyImages(limit: Int)
}
