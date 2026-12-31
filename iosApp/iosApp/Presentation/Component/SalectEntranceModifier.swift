import SwiftUI

/// 화면이 나타날 때 요소를 차례로 띄운다. 동작 줄이기가 켜져 있으면 움직임 없이 바로 보여 준다.
struct SalectEntranceModifier: ViewModifier {
    let entrance: SalectEntrance

    @Environment(\.accessibilityReduceMotion) private var isReduceMotionEnabled

    @State private var hasAppeared = false

    private var isShown: Bool {
        hasAppeared || isReduceMotionEnabled
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(isShown ? 1 : entrance.scale)
            .offset(y: isShown ? 0 : entrance.offsetY)
            .opacity(isShown ? 1 : entrance.opacity)
            .animation(entrance.animation, value: hasAppeared)
            .onAppear { hasAppeared = true }
    }
}
