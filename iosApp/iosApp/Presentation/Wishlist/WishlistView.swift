import Shared
import SwiftUI

struct WishlistView: View {
    /// 상품을 고르는 중인지. 메인 화면이 하단 바를 숨길 때 쓴다.
    @Binding var isSelecting: Bool

    let onNavigationAction: (NavigationAction) -> Void

    @StateObject private var viewModel: WishlistViewModel

    @State private var toastMessage: String?

    var body: some View {
        WishlistContentView(
            uiState: viewModel.uiState,
            onAction: viewModel.onAction
        )
        .overlay(alignment: .bottom) {
            SalectToast(message: $toastMessage)
                .padding(.horizontal, SalectSpacing.layoutMargin)
                .padding(.bottom, viewModel.uiState.isSelecting ? WishlistSelectionBar.height : 0)
                .padding(.bottom, SalectSpacing.space12)
        }
        .onChange(of: viewModel.uiState.isSelecting) { isSelecting = $0 }
        .onReceive(viewModel.event) { event in
            switch event {
            case .navigateToCapture:
                onNavigationAction(.navigateToCapture)
            case .presentSignInSheet:
                onNavigationAction(.presentSignInSheet)
            case .showMenuUnavailable:
                toastMessage = WishlistStrings.menuUnavailable
            case .showPinFailure(let error):
                toastMessage = WishlistStrings.pinFailure(error)
            case .showDeleteFailure(let error):
                toastMessage = WishlistStrings.deleteFailure(error)
            }
        }
    }

    init(
        viewModel: @autoclosure @escaping () -> WishlistViewModel,
        isSelecting: Binding<Bool>,
        onNavigationAction: @escaping (NavigationAction) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        _isSelecting = isSelecting
        self.onNavigationAction = onNavigationAction
    }
}

private struct WishlistContentView: View {
    let uiState: WishlistUiState

    let onAction: (WishlistAction) -> Void

    var body: some View {
        VStack(spacing: 0) {
            WishlistHeaderView(uiState: uiState, onAction: onAction)
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            if uiState.isSelecting {
                WishlistSelectionBar(
                    count: uiState.selectedIds.count,
                    isDeleting: uiState.isDeleting,
                    onClickDelete: { onAction(.clickDeleteSelected) }
                )
            }
        }
        .background(SalectColors.bgDefault.ignoresSafeArea())
    }

    @ViewBuilder
    private var content: some View {
        if uiState.isLoading {
            WishlistSkeletonList()
        } else if let error = uiState.error {
            failure(error)
        } else if uiState.items.isEmpty {
            SalectStateMessage(
                title: WishlistStrings.emptyTitle,
                description: WishlistStrings.emptyDescription,
                buttonTitle: WishlistStrings.emptyButton
            ) { onAction(.clickCapture) }
        } else if uiState.rows.isEmpty {
            SalectStateMessage(
                title: WishlistStrings.noPinnedTitle,
                description: WishlistStrings.noPinnedDescription
            )
        } else {
            list
        }
    }

    private var list: some View {
        List {
            ForEach(uiState.rows) { row in
                WishlistItemRow(
                    row: row,
                    isSelecting: uiState.isSelecting,
                    isSelected: uiState.selectedIds.contains(row.id),
                    onAction: onAction
                )
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
                .listRowBackground(SalectColors.bgDefault)
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    if !uiState.isSelecting {
                        Button(WishlistStrings.delete) { onAction(.clickDelete(id: row.id)) }
                            .tint(SalectColors.statusDangerMarker)
                    }
                }
            }
        }
        .listStyle(.plain)
    }

    @ViewBuilder
    private func failure(_ error: AppError) -> some View {
        if error is AppErrorUnauthorized {
            SalectStateMessage(
                title: WishlistStrings.signInTitle,
                description: WishlistStrings.signInDescription,
                buttonTitle: WishlistStrings.signInButton
            ) { onAction(.clickSignIn) }
        } else {
            SalectStateMessage(
                title: WishlistStrings.failureTitle,
                description: WishlistStrings.failureDescription(error),
                buttonTitle: error.isRetryable ? WishlistStrings.retryButton : nil
            ) { onAction(.clickRetry) }
        }
    }
}

struct WishlistView_Previews: PreviewProvider {
    static var previews: some View {
        WishlistContentView(uiState: WishlistSample.list, onAction: { _ in })
        WishlistContentView(uiState: WishlistSample.selecting, onAction: { _ in })
        WishlistContentView(uiState: WishlistUiState(isLoading: true), onAction: { _ in })
        WishlistContentView(uiState: WishlistUiState(), onAction: { _ in })
        WishlistContentView(
            uiState: WishlistUiState(error: AppErrorUnauthorized(cause: nil)),
            onAction: { _ in }
        )
    }
}
