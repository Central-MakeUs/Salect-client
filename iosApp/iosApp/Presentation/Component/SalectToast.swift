import SwiftUI

/// 화면 아래에 잠깐 떴다 사라지는 안내. `message`가 nil이면 보이지 않는다.
struct SalectToast: View {
    /// 되돌릴지 정할 시간을 주려고 더 오래 띄운다.
    static let undoDuration: UInt64 = 5_000_000_000

    private static let duration: UInt64 = 3_000_000_000

    private static let fadeDuration = 0.2

    private static let undoButtonSize: CGFloat = 32

    @Binding var message: String?

    /// 같은 문구를 이어서 띄울 때 바꾸면 처음부터 다시 센다.
    var showCount = 0

    /// 있으면 되돌리기 버튼을 둔다.
    var onUndo: (() -> Void)?

    var body: some View {
        ZStack {
            if let message = message {
                HStack(spacing: SalectSpacing.space12) {
                    SalectColors.accentLime
                        .frame(width: SalectSpacing.space8, height: SalectSpacing.space8)
                        .accessibilityHidden(true)
                    Text(message)
                        .salectTypography(.bodyDefault)
                        .foregroundColor(SalectColors.textInverse)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let onUndo = onUndo {
                        undoButton(onUndo)
                    }
                }
                .padding(.vertical, SalectSpacing.space8)
                .padding(.leading, SalectSpacing.space16)
                .padding(.trailing, SalectSpacing.space8)
                .frame(minHeight: SalectSpacing.sizeTouchTarget)
                .background(SalectColors.bgInverse, ignoresSafeAreaEdges: [])
                .transition(.opacity)
                .task(id: "\(showCount) \(message)") { await hideAfterDelay(message) }
            }
        }
        .animation(.easeOut(duration: Self.fadeDuration), value: message)
    }

    private func undoButton(_ onUndo: @escaping () -> Void) -> some View {
        Button(action: onUndo) {
            Image("IconUndo")
                .foregroundColor(SalectColors.accentLime)
                .frame(width: Self.undoButtonSize, height: Self.undoButtonSize)
                // 그림 자리는 두고 누르는 영역만 안내의 높이만큼 넓힌다.
                .contentShape(Rectangle().inset(by: -SalectSpacing.space8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(SalectComponentStrings.undo)
    }

    private func hideAfterDelay(_ message: String) async {
        UIAccessibility.post(notification: .announcement, argument: message)
        do {
            try await Task.sleep(nanoseconds: onUndo == nil ? Self.duration : Self.undoDuration)
            self.message = nil
        } catch {
            // 화면이 닫히거나 새 안내로 바뀌면 취소된다.
        }
    }
}
