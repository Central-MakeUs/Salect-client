import SwiftUI

struct OnboardingView: View {
    let onNavigationAction: (NavigationAction) -> Void

    @StateObject private var viewModel: OnboardingViewModel

    var body: some View {
        OnboardingContentView(
            uiState: viewModel.uiState,
            onAction: viewModel.onAction
        )
        .onReceive(viewModel.event) { event in
            switch event {
            case .navigateToCapture:
                onNavigationAction(.navigateToCapture)
            case .presentSignInSheet:
                onNavigationAction(.presentSignInSheet)
            }
        }
    }

    init(
        viewModel: @autoclosure @escaping () -> OnboardingViewModel,
        onNavigationAction: @escaping (NavigationAction) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        self.onNavigationAction = onNavigationAction
    }
}

private struct OnboardingContentView: View {
    let uiState: OnboardingUiState

    let onAction: (OnboardingAction) -> Void

    var body: some View {
        GeometryReader { proxy in
            let layout = OnboardingLayout(availableHeight: proxy.size.height)
            let width = proxy.size.width - SalectSpacing.layoutMargin * 2

            VStack(spacing: 0) {
                if layout.isScrollRequired {
                    ScrollView {
                        page(width: width, layout: layout)
                    }
                } else {
                    page(width: width, layout: layout)
                    Spacer(minLength: 0)
                }
                footer
            }
            .padding(.horizontal, SalectSpacing.layoutMargin)
        }
        .background(SalectColors.bgDefault.ignoresSafeArea())
    }

    private var progress: some View {
        let pages = OnboardingPage.allCases
        let currentIndex = pages.firstIndex(of: uiState.page) ?? 0

        return HStack(spacing: SalectSpacing.space8) {
            ForEach(pages, id: \.self) { page in
                let isReached = (pages.firstIndex(of: page) ?? 0) <= currentIndex

                (isReached ? SalectColors.iconPrimary : SalectColors.borderBudgetTrack)
                    .frame(width: OnboardingLayout.progressWidth, height: SalectSpacing.space4)
            }
        }
        .salectEntrance(OnboardingMotion.Page.progress)
        .accessibilityElement()
        .accessibilityLabel(OnboardingStrings.progress(current: currentIndex + 1, total: pages.count))
    }

    private var footer: some View {
        VStack(spacing: 0) {
            switch uiState.page {
            case .real:
                SalectActionButton(title: OnboardingStrings.next) { onAction(.clickNext) }
                Color.clear
                    .frame(height: OnboardingLayout.footerHeight)
            case .select:
                SalectActionButton(title: OnboardingStrings.addFirstItem) { onAction(.clickAddFirstItem) }
                signInButton
                    .frame(height: OnboardingLayout.footerHeight)
            }
        }
    }

    private var signInButton: some View {
        Button {
            onAction(.clickSignIn)
        } label: {
            Text(OnboardingStrings.signIn)
                .salectTypography(.bodySmall)
                .foregroundColor(SalectColors.textSecondary)
                .padding(.top, SalectSpacing.space10)
                .frame(maxWidth: .infinity)
                .frame(height: SalectSpacing.sizeTouchTarget)
                .contentShape(Rectangle())
        }
        .salectEntrance(OnboardingMotion.Page.signIn)
    }

    private func page(width: CGFloat, layout: OnboardingLayout) -> some View {
        VStack(alignment: .leading, spacing: OnboardingLayout.sectionSpacing) {
            progress
            switch uiState.page {
            case .real:
                OnboardingRealView(width: width, height: layout.visualHeight)
                OnboardingMessageView(
                    keyword: OnboardingStrings.realKeyword,
                    title: OnboardingStrings.realTitle,
                    description: OnboardingStrings.realDescription,
                    delay: OnboardingMotion.Real.keywordStart
                )
            case .select:
                OnboardingSelectView(width: width, height: layout.visualHeight)
                OnboardingMessageView(
                    keyword: OnboardingStrings.selectKeyword,
                    title: OnboardingStrings.selectTitle,
                    description: OnboardingStrings.selectDescription,
                    delay: OnboardingMotion.Select.keywordStart
                )
            }
        }
        .padding(.top, OnboardingLayout.progressTop)
        .frame(maxWidth: .infinity, alignment: .leading)
        .id(uiState.page)
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingContentView(uiState: OnboardingUiState(page: .real), onAction: { _ in })
        OnboardingContentView(uiState: OnboardingUiState(page: .select), onAction: { _ in })
    }
}
