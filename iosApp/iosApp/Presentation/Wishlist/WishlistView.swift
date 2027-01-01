import Shared
import SwiftUI

struct WishlistView: View {
    private static let dialogFadeDuration = 0.2

    /// 상품을 고르는 중인지. 메인 화면이 하단 바를 숨길 때 쓴다.
    @Binding var isSelecting: Bool

    /// 로그인 시트나 가입 화면이 떠 있는지
    let isAuthenticating: Bool

    let onNavigationAction: (NavigationAction) -> Void

    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var viewModel: WishlistViewModel

    @State private var toastMessage: String?

    @State private var toastCount = 0

    @State private var isToastUndoable = false

    var body: some View {
        WishlistContentView(
            uiState: viewModel.uiState,
            onAction: viewModel.onAction
        )
        .overlay(alignment: .bottom) {
            SalectToast(
                message: $toastMessage,
                showCount: toastCount,
                onUndo: isToastUndoable ? undoDelete : nil
            )
                .padding(.horizontal, SalectSpacing.layoutMargin)
                .padding(.bottom, viewModel.uiState.isSelecting ? WishlistSelectionBar.height : 0)
                .padding(.bottom, SalectSpacing.space12)
        }
        .overlay { deletionDialog }
        .onChange(of: viewModel.uiState.isSelecting) { isSelecting = $0 }
        .onChange(of: isAuthenticating) { isAuthenticating in
            if !isAuthenticating {
                viewModel.onAction(.finishAuthenticating)
            }
        }
        .onChange(of: scenePhase) { scenePhase in
            if scenePhase == .background {
                viewModel.onAction(.enterBackground)
                hideUndo()
            }
        }
        .onReceive(viewModel.event) { event in
            switch event {
            case .navigateToCapture:
                onNavigationAction(.navigateToCapture)
            case .presentSignInSheet:
                onNavigationAction(.presentSignInSheet)
            case .showMenuUnavailable:
                showToast(WishlistStrings.menuUnavailable)
            case .showDeleted(let count, let isUndoable):
                showToast(WishlistStrings.deleted(count), isUndoable: isUndoable)
            case .showPinFailure(let error):
                showToast(WishlistStrings.pinFailure(error))
            case .showDeleteFailure(let error):
                showToast(WishlistStrings.deleteFailure(error))
            }
        }
    }

    /// 팝업 뒤의 어두운 배경이 하단 바까지 덮게 한다. 상품을 고르는 동안에는 하단 바가 없다.
    private var deletionDialog: some View {
        ZStack {
            if let deletion = viewModel.uiState.deletion {
                WishlistDeletionDialog(
                    deletion: deletion,
                    images: viewModel.uiState.images,
                    isDeleting: viewModel.uiState.isDeleting,
                    onAction: viewModel.onAction
                )
                .padding(.bottom, viewModel.uiState.isSelecting ? 0 : -SalectTabBar.height)
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: Self.dialogFadeDuration), value: viewModel.uiState.deletion != nil)
    }

    private func showToast(_ message: String, isUndoable: Bool = false) {
        toastMessage = message
        toastCount += 1
        isToastUndoable = isUndoable
    }

    /// 나가면서 서버에서 지웠으므로 더는 되돌릴 수 없다.
    private func hideUndo() {
        if isToastUndoable {
            toastMessage = nil
        }
    }

    private func undoDelete() {
        toastMessage = nil
        viewModel.onAction(.clickUndoDelete)
    }

    init(
        viewModel: @autoclosure @escaping () -> WishlistViewModel,
        isSelecting: Binding<Bool>,
        isAuthenticating: Bool,
        onNavigationAction: @escaping (NavigationAction) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        _isSelecting = isSelecting
        self.isAuthenticating = isAuthenticating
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
            SalectEditorialState(
                headlines: WishlistStrings.emptyHeadlines,
                title: WishlistStrings.emptyTitle,
                description: WishlistStrings.emptyDescription,
                buttonTitle: WishlistStrings.emptyButton,
                isOffline: false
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
                    image: uiState.images[row.id] ?? .loading,
                    isSelecting: uiState.isSelecting,
                    isSelected: uiState.selectedIds.contains(row.id),
                    onAction: onAction
                )
                .onAppear { onAction(.showItem(id: row.id)) }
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
        } else if error is AppErrorNetworkError {
            SalectEditorialState(
                headlines: WishlistStrings.offlineHeadlines,
                title: WishlistStrings.offlineTitle,
                description: WishlistStrings.offlineDescription,
                buttonTitle: WishlistStrings.offlineButton,
                isOffline: true
            ) { onAction(.clickRetry) }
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
            uiState: WishlistUiState(error: AppErrorNetworkError(cause: nil)),
            onAction: { _ in }
        )
    }
}
