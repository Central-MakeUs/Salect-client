import SwiftUI

/// 받는 중인 자리를 채우는 스켈레톤. 밝은 띠가 왼쪽에서 오른쪽으로 지나간다.
/// 동작 줄이기가 켜져 있으면 띠 없이 바탕색만 보여 준다.
struct SalectSkeleton: View {
    private static let shimmerAnimation = Animation.linear(duration: 1.2).repeatForever(autoreverses: false)

    private static let shimmerGradient = Gradient(stops: [
        .init(color: SalectColors.skeletonBase, location: 0),
        .init(color: SalectColors.skeletonBase, location: 0.3),
        .init(color: SalectColors.skeletonHighlight, location: 0.5),
        .init(color: SalectColors.skeletonBase, location: 0.7),
        .init(color: SalectColors.skeletonBase, location: 1)
    ])

    @Environment(\.accessibilityReduceMotion) private var isReduceMotionEnabled

    @State private var hasAppeared = false

    var body: some View {
        SalectColors.skeletonBase
            .overlay {
                if !isReduceMotionEnabled {
                    shimmer
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }

    private var shimmer: some View {
        GeometryReader { proxy in
            LinearGradient(gradient: Self.shimmerGradient, startPoint: .leading, endPoint: .trailing)
                .offset(x: hasAppeared ? proxy.size.width : -proxy.size.width)
                .animation(Self.shimmerAnimation, value: hasAppeared)
        }
        .onAppear { hasAppeared = true }
    }
}
