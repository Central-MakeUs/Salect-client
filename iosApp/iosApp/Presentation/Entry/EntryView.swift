import SwiftUI

/// 스플래시. 검은 화면을 흰 면이 오른쪽에서 밀고 들어온 뒤 메인이나 서비스 소개로 넘어간다.
struct EntryView: View {
    /// 피그마 모션(2초)의 길이.
    private static let duration: UInt64 = 2_000_000_000

    let onNavigationAction: (NavigationAction) -> Void

    @StateObject private var viewModel: EntryViewModel

    @State private var hasStarted = false

    var body: some View {
        EntryContentView(isRevealed: hasStarted)
            .task {
                hasStarted = true
                do {
                    try await Task.sleep(nanoseconds: Self.duration)
                    viewModel.onAction(.finishSplash)
                } catch {
                    // 화면이 사라져 취소되면 이동하지 않는다.
                }
            }
            .onReceive(viewModel.event) { event in
                switch event {
                case .navigateToOnboarding:
                    onNavigationAction(.navigateToOnboarding)
                case .navigateToMain:
                    onNavigationAction(.navigateToMain)
                }
            }
    }

    init(
        viewModel: @autoclosure @escaping () -> EntryViewModel,
        onNavigationAction: @escaping (NavigationAction) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        self.onNavigationAction = onNavigationAction
    }
}

private struct EntryContentView: View {
    private static let revealStart = 0.58

    private static let revealDuration = 0.56

    private static let revealAnimation = Animation
        .timingCurve(0.76, 0, 0.24, 1, duration: revealDuration)
        .delay(revealStart)

    private static let seamFadeDuration = 0.08

    private static let seamOpacity = 0.9

    let isRevealed: Bool

    @Environment(\.accessibilityReduceMotion) private var isReduceMotionEnabled

    @State private var isSeamShown = false

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                SalectColors.bgInverse
                Image("LogoOnDark")
                whitePanel(width: proxy.size.width)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
        .accessibilityElement()
        .accessibilityLabel(EntryStrings.brand)
        .onChange(of: isRevealed) { isRevealed in
            if isRevealed && !isReduceMotionEnabled {
                showSeam()
            }
        }
    }

    private func showSeam() {
        let hideStart = Self.revealStart + Self.revealDuration - Self.seamFadeDuration

        withAnimation(.easeInOut(duration: Self.seamFadeDuration).delay(Self.revealStart)) {
            isSeamShown = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + hideStart) {
            withAnimation(.easeInOut(duration: Self.seamFadeDuration)) {
                isSeamShown = false
            }
        }
    }

    /// 로고는 제자리에 두고 흰 면의 경계만 움직여, 경계가 지나간 부분부터 로고 색이 바뀐다.
    @ViewBuilder
    private func whitePanel(width: CGFloat) -> some View {
        let panel = ZStack {
            SalectColors.bgDefault
            Image("LogoOnLight")
        }

        if isReduceMotionEnabled {
            panel
                .opacity(isRevealed ? 1 : 0)
                .animation(.easeInOut(duration: Self.revealDuration).delay(Self.revealStart), value: isRevealed)
        } else {
            panel
                .mask(alignment: .leading) {
                    Rectangle().offset(x: isRevealed ? 0 : width)
                }
                .overlay(alignment: .leading) {
                    SalectColors.accentLime
                        .frame(width: SalectSpacing.space2)
                        .opacity(isSeamShown ? Self.seamOpacity : 0)
                        .offset(x: isRevealed ? 0 : width)
                }
                .animation(Self.revealAnimation, value: isRevealed)
        }
    }
}

struct EntryView_Previews: PreviewProvider {
    static var previews: some View {
        EntryContentView(isRevealed: false)
        EntryContentView(isRevealed: true)
    }
}
