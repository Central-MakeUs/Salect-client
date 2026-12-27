enum CaptureEvent: Equatable {
    /// 고른 캡처 중 일부나 전부를 읽지 못했다.
    case showReadFailure(count: Int)
}
