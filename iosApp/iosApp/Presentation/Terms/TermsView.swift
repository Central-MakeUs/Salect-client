import Shared
import SwiftUI

struct TermsView: View {
    let onNavigationAction: (NavigationAction) -> Void

    @StateObject private var viewModel: TermsViewModel

    @State private var toastMessage: String?

    @State private var detailUrl: URL?

    private var isDetailPresented: Binding<Bool> {
        Binding(
            get: { detailUrl != nil },
            set: { isPresented in
                if !isPresented {
                    detailUrl = nil
                }
            }
        )
    }

    var body: some View {
        TermsContentView(
            uiState: viewModel.uiState,
            onAction: viewModel.onAction
        )
        .overlay(alignment: .bottom) {
            SalectToast(message: $toastMessage)
                .padding(.horizontal, SalectSpacing.layoutMargin)
                .padding(.bottom, TermsContentView.actionsHeight + SalectSpacing.space12)
        }
        .sheet(isPresented: isDetailPresented) {
            if let url = detailUrl {
                SalectSafariView(url: url)
                    .ignoresSafeArea()
            }
        }
        .onReceive(viewModel.event) { event in
            switch event {
            case .navigateBack:
                onNavigationAction(.navigateBack)
            case .openDetail(let url):
                detailUrl = url
            case .finishSignUp:
                onNavigationAction(.finishSignUp)
            case .showFailure:
                toastMessage = TermsStrings.signUpFailure
            case .restartSignIn(let error):
                onNavigationAction(.restartSignIn(error))
            }
        }
    }

    init(
        viewModel: @autoclosure @escaping () -> TermsViewModel,
        onNavigationAction: @escaping (NavigationAction) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        self.onNavigationAction = onNavigationAction
    }
}

private struct TermsContentView: View {
    static let actionsHeight = SalectSpacing.sizeActionHeight + bottomSpacing

    private static let bottomSpacing: CGFloat = 18

    private static let backTop: CGFloat = 5

    private static let titleTop: CGFloat = 12

    /// 24pt 아이콘이 왼쪽 여백에 맞도록 터치 영역이 넘치는 만큼
    private static let backInset = (SalectSpacing.sizeTouchTarget - SalectSpacing.space24) / 2

    let uiState: TermsUiState

    let onAction: (TermsAction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            backButton
            ScrollView {
                VStack(alignment: .leading, spacing: SalectSpacing.space32) {
                    heading
                    choices
                }
                .padding(.top, Self.titleTop)
            }
            SalectActionButton(title: TermsStrings.agreeAndContinue, isLoading: uiState.isSigningUp) {
                onAction(.clickContinue)
            }
            .disabled(!uiState.isContinueEnabled)
            .padding(.bottom, Self.bottomSpacing)
        }
        .padding(.horizontal, SalectSpacing.layoutMargin)
        .background(SalectColors.bgDefault.ignoresSafeArea())
    }

    private var backButton: some View {
        Button {
            onAction(.clickBack)
        } label: {
            Image("IconBack")
                .foregroundColor(SalectColors.iconPrimary)
                .frame(width: SalectSpacing.sizeTouchTarget, height: SalectSpacing.sizeTouchTarget)
                .contentShape(Rectangle())
        }
        .padding(.leading, -Self.backInset)
        .padding(.top, Self.backTop)
        .accessibilityLabel(TermsStrings.back)
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: SalectSpacing.space8) {
            Text(TermsStrings.title)
                .salectTypography(.headingScreenKR)
                .foregroundColor(SalectColors.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(TermsStrings.description)
                .salectTypography(.bodyDefault)
                .foregroundColor(SalectColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var choices: some View {
        switch uiState.loadState {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity)
                .accessibilityLabel(TermsStrings.loading)
        case .loaded(let terms):
            VStack(spacing: SalectSpacing.space16) {
                agreeAllButton
                VStack(spacing: 0) {
                    ForEach(terms, id: \.type) { item in
                        TermsRow(terms: item, isAgreed: uiState.isAgreed(item), onAction: onAction)
                        SalectColors.borderDefault
                            .frame(height: 1)
                    }
                }
            }
        case .failed(let error):
            loadFailure(isRetryable: error.isRetryable)
        }
    }

    private var agreeAllButton: some View {
        Button {
            onAction(.clickAgreeAll)
        } label: {
            HStack(spacing: SalectSpacing.space12) {
                SalectCheckbox(isChecked: uiState.isAllAgreed)
                Text(TermsStrings.agreeAll)
                    .salectTypography(.bodyTitle)
                    .foregroundColor(SalectColors.textPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, SalectSpacing.space16)
            .frame(height: TermsRow.height)
            .contentShape(Rectangle())
            .overlay {
                RoundedRectangle(cornerRadius: SalectSpacing.radiusButton)
                    .strokeBorder(uiState.isAllAgreed ? SalectColors.borderStrong : SalectColors.borderDefault)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(uiState.isAllAgreed ? .isSelected : [])
    }

    private func loadFailure(isRetryable: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(isRetryable ? TermsStrings.loadFailure : TermsStrings.loadUnavailable)
                .salectTypography(.bodyDefault)
                .foregroundColor(SalectColors.textSecondary)
            if isRetryable {
                Button {
                    onAction(.clickRetry)
                } label: {
                    Text(TermsStrings.retry)
                        .salectTypography(.bodyEmphasis)
                        .foregroundColor(SalectColors.textPrimary)
                        .frame(height: SalectSpacing.sizeTouchTarget)
                        .contentShape(Rectangle())
                }
            }
        }
    }
}

struct TermsView_Previews: PreviewProvider {
    private static let terms = [
        Terms(type: "SERVICE", version: "1", title: "Service", url: "https://example.com", isRequired: true),
        Terms(type: "PRIVACY", version: "1", title: "Privacy", url: "https://example.com", isRequired: true)
    ]

    static var previews: some View {
        TermsContentView(uiState: TermsUiState(loadState: .loaded(terms)), onAction: { _ in })
        TermsContentView(
            uiState: TermsUiState(loadState: .loaded(terms), agreedTypes: ["SERVICE", "PRIVACY"], isContinueEnabled: true),
            onAction: { _ in }
        )
        TermsContentView(uiState: TermsUiState(loadState: .failed(AppErrorNetworkError(cause: nil))), onAction: { _ in })
    }
}
