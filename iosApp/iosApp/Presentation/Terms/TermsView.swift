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
        case .loaded:
            VStack(spacing: SalectSpacing.space16) {
                agreeAllButton
                VStack(spacing: SalectSpacing.space4) {
                    agreementRows
                    ForEach(uiState.linkTerms, id: \.type, content: linkButton)
                }
            }
        case .failed(let error):
            loadFailure(isRetryable: error.isRetryable)
        }
    }

    private var agreementRows: some View {
        VStack(spacing: 0) {
            ForEach(uiState.agreementTerms, id: \.type) { item in
                TermsRow(terms: item, isAgreed: uiState.isAgreed(item), onAction: onAction)
                SalectColors.borderDefault
                    .frame(height: 1)
            }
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

    private func linkButton(_ terms: Terms) -> some View {
        Button {
            onAction(.clickDetail(terms))
        } label: {
            Text(TermsStrings.detail(terms.title))
                .underline()
                .salectTypography(.bodySmall)
                .foregroundColor(SalectColors.textSecondary)
                .frame(height: SalectSpacing.sizeTouchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .leading)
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
        makeTerms("SERVICE", url: "https://example.com", isRequired: true),
        makeTerms("AGE_OVER_14", url: nil, isRequired: true),
        makeTerms("BENEFIT_NOTIFICATION", url: "https://example.com", isRequired: false),
        makeTerms("PRIVACY", url: "https://example.com", isRequired: false, isAgreementNeeded: false)
    ]

    private static let agreedTypes: Set = ["SERVICE", "AGE_OVER_14", "BENEFIT_NOTIFICATION"]

    static var previews: some View {
        TermsContentView(uiState: TermsUiState(loadState: .loaded(terms)), onAction: { _ in })
        TermsContentView(
            uiState: TermsUiState(loadState: .loaded(terms), agreedTypes: agreedTypes, isContinueEnabled: true),
            onAction: { _ in }
        )
        TermsContentView(uiState: TermsUiState(loadState: .failed(AppErrorNetworkError(cause: nil))), onAction: { _ in })
    }

    private static func makeTerms(
        _ type: String,
        url: String?,
        isRequired: Bool,
        isAgreementNeeded: Bool = true
    ) -> Terms {
        Terms(
            type: type,
            version: "1",
            title: type,
            url: url,
            isRequired: isRequired,
            isAgreementNeeded: isAgreementNeeded
        )
    }
}
