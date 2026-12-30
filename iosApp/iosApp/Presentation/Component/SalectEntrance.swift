import SwiftUI

/// 요소 하나가 나타나는 움직임의 값. 피그마 모션의 시작·끝 시각과 이동 거리를 그대로 적는다.
struct SalectEntrance {
    /// 화면이 나타난 뒤 움직임이 시작되는 시각(초)
    let start: Double

    /// 움직임이 끝나는 시각(초)
    let end: Double

    var offsetY: CGFloat = 0

    var scale: CGFloat = 1

    /// 시작할 때의 불투명도
    var opacity: Double = 0

    var animation: Animation {
        .timingCurve(0.16, 1, 0.3, 1, duration: end - start).delay(start)
    }

    /// 같은 움직임을 `delay`초 늦게 시작한다.
    func delayed(by delay: Double) -> SalectEntrance {
        SalectEntrance(start: start + delay, end: end + delay, offsetY: offsetY, scale: scale, opacity: opacity)
    }
}
