import SwiftUI

/// 화면 아래에서 올라오는 시트. 어두운 배경을 누르거나 아래로 끌면 닫기를 요청한다.
struct SalectBottomSheet<Content: View>: View {
    private static var overlayDuration: Double { 0.22 }

    private static var sheetDuration: Double { 0.32 }

    private static var cornerRadius: CGFloat { 16 }

    private static var grabberWidth: CGFloat { 36 }

    /// 이만큼 아래로 끌고 놓으면 닫는다.
    private static var dismissDistance: CGFloat { 80 }

    let isPresented: Bool

    let onDismiss: () -> Void

    @ViewBuilder let content: () -> Content

    @GestureState private var dragDistance: CGFloat = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            if isPresented {
                SalectColors.surfaceOverlay
                    .ignoresSafeArea()
                    .onTapGesture(perform: onDismiss)
                    .accessibilityHidden(true)
                    .transition(.opacity.animation(Self.animation(duration: Self.overlayDuration)))
                sheet
                    .offset(y: dragDistance)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(Self.animation(duration: Self.sheetDuration), value: isPresented)
        .animation(Self.animation(duration: Self.overlayDuration), value: dragDistance == 0)
    }

    private var sheet: some View {
        VStack(spacing: 0) {
            SalectColors.borderDefault
                .frame(width: Self.grabberWidth, height: SalectSpacing.space4)
                .cornerRadius(SalectSpacing.space2)
                .padding(.top, SalectSpacing.space12)
                .accessibilityHidden(true)
            content()
        }
        .frame(maxWidth: .infinity)
        .background(sheetBackground)
        .gesture(dragToDismiss)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, onDismiss)
    }

    /// 위 모서리만 둥글어 보이도록 아래 모서리는 화면 밖으로 내린다.
    private var sheetBackground: some View {
        RoundedRectangle(cornerRadius: Self.cornerRadius, style: .circular)
            .fill(SalectColors.surfaceSheet)
            .padding(.bottom, -Self.cornerRadius)
            .ignoresSafeArea(edges: .bottom)
    }

    private var dragToDismiss: some Gesture {
        DragGesture()
            .updating($dragDistance) { value, distance, _ in
                distance = max(value.translation.height, 0)
            }
            .onEnded { value in
                if value.translation.height > Self.dismissDistance {
                    onDismiss()
                }
            }
    }

    private static func animation(duration: Double) -> Animation {
        .timingCurve(0.22, 1, 0.36, 1, duration: duration)
    }
}
