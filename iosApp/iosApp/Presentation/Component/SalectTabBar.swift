import SwiftUI

/// 피그마 `SALECT / Navigation / Tab bar`. 가운데 [담기]는 선택된 탭을 바꾸지 않는 동작 버튼이다.
struct SalectTabBar: View {
    /// 홈 인디케이터 자리(34)를 뺀 높이
    static let height: CGFloat = 54

    let selectedTab: MainTab

    let onSelectTab: (MainTab) -> Void

    let onClickCapture: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.leading, id: \.self, content: tabButton)
            captureButton
            ForEach(MainTab.trailing, id: \.self, content: tabButton)
        }
        .frame(height: Self.height)
        .overlay(alignment: .top) {
            SalectColors.borderDefault
                .frame(height: 1)
        }
        .background(SalectColors.bgDefault.ignoresSafeArea(edges: .bottom))
    }

    private var captureButton: some View {
        Button(action: onClickCapture) {
            TabBarItem(title: MainStrings.capture, titleColor: SalectColors.textSecondary) {
                Image("IconTabCapture")
                    .foregroundColor(SalectColors.iconPrimary)
                    .background(SalectColors.accentLime)
                    .cornerRadius(SalectSpacing.radiusChip)
            }
        }
        .buttonStyle(.plain)
    }

    private func tabButton(_ tab: MainTab) -> some View {
        let isSelected = tab == selectedTab

        return Button {
            onSelectTab(tab)
        } label: {
            TabBarItem(
                title: tab.title,
                titleColor: isSelected ? SalectColors.textPrimary : SalectColors.textSecondary
            ) {
                Image(tab.iconName)
                    .foregroundColor(isSelected ? SalectColors.iconPrimary : SalectColors.iconSecondary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct TabBarItem<Icon: View>: View {
    let title: String

    let titleColor: Color

    @ViewBuilder let icon: () -> Icon

    var body: some View {
        VStack(spacing: SalectSpacing.space2) {
            icon()
                .accessibilityHidden(true)
            Text(title)
                .salectTypography(.captionMeta)
                .foregroundColor(titleColor)
                .lineLimit(1)
        }
        .padding(.top, SalectSpacing.space10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .contentShape(Rectangle())
    }
}

struct SalectTabBar_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            ForEach(MainTab.leading + MainTab.trailing, id: \.self) { tab in
                SalectTabBar(selectedTab: tab, onSelectTab: { _ in }, onClickCapture: {})
            }
        }
    }
}
