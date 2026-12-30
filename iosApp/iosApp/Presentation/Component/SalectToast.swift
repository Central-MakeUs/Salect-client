import SwiftUI

/// 화면 아래에 잠깐 떴다 사라지는 안내. `message`가 nil이면 보이지 않는다.
struct SalectToast: View {
    private static let duration: UInt64 = 3_000_000_000

    private static let fadeDuration = 0.2

    @Binding var message: String?

    var body: some View {
        ZStack {
            if let message = message {
                Text(message)
                    .salectTypography(.bodySmallEmphasis)
                    .foregroundColor(SalectColors.textInverse)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(SalectSpacing.space16)
                    .background(SalectColors.bgInverse)
                    .transition(.opacity)
                    .task(id: message) { await hideAfterDelay(message) }
            }
        }
        .animation(.easeOut(duration: Self.fadeDuration), value: message)
    }

    private func hideAfterDelay(_ message: String) async {
        UIAccessibility.post(notification: .announcement, argument: message)
        do {
            try await Task.sleep(nanoseconds: Self.duration)
            self.message = nil
        } catch {
            // 화면이 닫히거나 새 안내로 바뀌면 취소된다.
        }
    }
}
