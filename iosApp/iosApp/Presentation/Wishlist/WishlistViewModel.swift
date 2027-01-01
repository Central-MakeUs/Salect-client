import Combine
import os
import Shared

@MainActor
final class WishlistViewModel: ObservableObject {
    private let getWishlistUseCase: GetWishlistUseCase

    private let updateWishlistPinUseCase: UpdateWishlistPinUseCase

    private let deleteWishlistItemsUseCase: DeleteWishlistItemsUseCase

    private let checkWishlistDeletionUseCase: CheckWishlistDeletionUseCase

    private let getCurrentUserUseCase: GetCurrentUserUseCase

    private let wishlistListPolicy: WishlistListPolicy

    private let priceSignalPolicy: PriceSignalPolicy

    private let productImageStore: ProductImageStore

    /// 삭제한 뒤 서버에서 지우기까지 기다리는 시간
    private let undoDuration: UInt64

    private let logger = Logger(subsystem: "com.salect.salect", category: "Wishlist")

    private let eventSubject = PassthroughSubject<WishlistEvent, Never>()
    var event: AnyPublisher<WishlistEvent, Never> { eventSubject.eraseToAnyPublisher() }

    /// 고정 요청을 보내고 답을 기다리는 상품. 답이 오기 전에 다시 눌러도 요청을 겹쳐 보내지 않는다.
    private var pinningIds: Set<Int64> = []

    private var userSubscription: CurrentUserSubscription?

    /// 마지막으로 알려진 사용자. 구독이 첫 값을 주기 전에는 nil이다.
    private var currentUser: CurrentUser?

    /// 로그인이 풀려 하지 못한 일. 로그인한 뒤 목록을 받으면 한 번만 하고, 로그인하지 않으면 버린다(3-2장).
    private var pendingAction: (() -> Void)?

    /// 화면에서는 지웠지만 되돌릴 수 있어 서버에는 아직 보내지 않은 상품
    private var undoableItems: [WishlistItem] = []

    private var undoTask: Task<Void, Never>?

    @Published private(set) var uiState = WishlistUiState()

    private func toError(_ result: any AppResult) -> AppError {
        let error = (result as? AppResultFailure)?.error ?? AppErrorUnknown(cause: nil)
        let cause = error.cause?.message ?? "-"

        logger.error("위시리스트 요청 실패 \(error.code, privacy: .public): \(cause, privacy: .private)")
        return error
    }

    /// 로그인이 풀렸으면 이전 계정의 상품을 남기지 않는다.
    private func endSession() {
        undoTask?.cancel()
        undoableItems = []
        uiState.items = []
        uiState.deletion = nil
        uiState.error = AppErrorUnauthorized(cause: nil)
        stopSelecting()
        updateRows()
    }

    /// 로그인이 풀려 실패했으면 이유를 알리는 대신 로그인 시트를 띄우고, 로그인하면 `retry`를 한다.
    private func handleFailure(_ error: AppError, event: WishlistEvent, retry: @escaping () -> Void) {
        if error is AppErrorUnauthorized {
            pendingAction = retry
            endSession()
            eventSubject.send(.presentSignInSheet)
        } else {
            eventSubject.send(event)
        }
    }

    /// 상품이나 조건이 바뀔 때마다 보여 줄 목록을 다시 만든다. 화면에서 사라진 상품은 선택에서도 뺀다.
    private func updateRows() {
        uiState.categories = wishlistListPolicy.countByCategory(items: uiState.items)
        if !uiState.categories.contains(where: { $0.category == uiState.selectedCategory }) {
            uiState.selectedCategory = nil
        }
        uiState.rows = wishlistListPolicy.arrange(
            items: uiState.items,
            category: uiState.selectedCategory,
            isPinnedOnly: uiState.isPinnedOnly,
            sort: uiState.sort
        )
        .map { WishlistRowItem(item: $0, signal: priceSignalPolicy.decide(item: $0)) }
        uiState.selectedIds.formIntersection(uiState.rows.map(\.id))
    }

    private func runPendingAction() {
        let action = pendingAction

        pendingAction = nil
        action?()
    }

    private func executeLoad() async {
        var isLoaded = false

        do {
            let result = try await getWishlistUseCase.invoke()

            if let items = (result as? AppResultSuccess<NSArray>)?.data as? [WishlistItem] {
                uiState.items = items
                updateRows()
                isLoaded = true
            } else {
                uiState.error = toError(result)
            }
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
        }
        uiState.isLoading = false
        if isLoaded {
            runPendingAction()
        }
    }

    private func load() {
        if !uiState.isLoading {
            uiState.isLoading = true
            uiState.error = nil
            Task { await executeLoad() }
        }
    }

    /// 로그인이 끝나면 목록을 비우고, 다시 로그인하면 새 계정의 목록을 받는다.
    private func updateUser(_ user: CurrentUser) {
        let previous = currentUser

        currentUser = user
        if user == .guest && previous == .member {
            endSession()
        } else if user == .member && previous == .guest {
            load()
        }
    }

    private func executeFinishAuthenticating() async {
        do {
            let result = try await getCurrentUserUseCase.invoke(now: .now)

            if (result as? AppResultSuccess<CurrentUser>)?.data != .member {
                pendingAction = nil
            } else if uiState.error is AppErrorUnauthorized {
                load()
            }
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
        }
    }

    private func executePin(id: Int64, isPinned: Bool) async {
        do {
            let result = try await updateWishlistPinUseCase.invoke(id: id, isPinned: isPinned)

            if let updated = (result as? AppResultSuccess<WishlistItem>)?.data {
                uiState.items = uiState.items.map { $0.id == updated.id ? updated : $0 }
                updateRows()
            } else {
                let error = toError(result)

                handleFailure(error, event: .showPinFailure(error)) { [weak self] in
                    self?.updatePin(id: id, isPinned: isPinned)
                }
            }
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
        }
        pinningIds.remove(id)
    }

    /// 다른 계정으로 로그인해 목록에 없는 상품은 건너뛴다.
    private func updatePin(id: Int64, isPinned: Bool) {
        if uiState.items.contains(where: { $0.id == id }), pinningIds.insert(id).inserted {
            Task { await executePin(id: id, isPinned: isPinned) }
        }
    }

    private func togglePin(id: Int64) {
        if let item = uiState.items.first(where: { $0.id == id }) {
            updatePin(id: id, isPinned: !item.isPinned)
        }
    }

    private func executeLoadImage(id: Int64) async {
        let image = await productImageStore.load(itemId: id)

        uiState.images[id] = image.map { .loaded($0) } ?? .unavailable
    }

    private func loadImage(id: Int64) {
        if uiState.images[id] == nil {
            uiState.images[id] = .loading
            Task { await executeLoadImage(id: id) }
        }
    }

    /// 서버에서 지우고 저장한 사진도 지운다. 지우지 못하면 이유를 돌려준다.
    private func executeDelete(_ ids: [Int64]) async -> AppError? {
        do {
            let result = try await deleteWishlistItemsUseCase.invoke(ids: ids.map { KotlinLong(value: $0) })

            if result is AppResultFailure {
                return toError(result)
            } else {
                await productImageStore.remove(itemIds: ids)
                return nil
            }
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
            return nil
        }
    }

    private func handleDeleteFailure(_ error: AppError, ids: [Int64]) {
        handleFailure(error, event: .showDeleteFailure(error)) { [weak self] in self?.delete(Set(ids)) }
    }

    private func executeCommitDelete(_ items: [WishlistItem]) async {
        let ids = items.map(\.id)

        if let error = await executeDelete(ids) {
            uiState.items += items
            updateRows()
            handleDeleteFailure(error, ids: ids)
        }
    }

    /// 되돌릴 수 있게 남겨 둔 상품을 서버에서 지운다.
    private func commitDelete() {
        let items = undoableItems

        undoTask?.cancel()
        undoableItems = []
        if !items.isEmpty {
            Task { await executeCommitDelete(items) }
        }
    }

    private func executeUndoTimer() async {
        do {
            try await Task.sleep(nanoseconds: undoDuration)
            commitDelete()
        } catch {
            // 되돌리거나 먼저 지우면 취소된다.
        }
    }

    /// 조합에 없는 상품은 바로 화면에서 빼고, 되돌릴 시간이 지나면 서버에서 지운다.
    /// 서버에서 먼저 지우면 다시 담아도 고정과 담은 시각이 사라진다.
    private func hideForUndo(_ items: [WishlistItem]) {
        undoableItems = items
        uiState.items.removeAll { items.contains($0) }
        stopSelecting()
        updateRows()
        eventSubject.send(.showDeleted(count: items.count, isUndoable: true))
        undoTask = Task { await executeUndoTimer() }
    }

    private func undoDelete() {
        undoTask?.cancel()
        uiState.items += undoableItems
        undoableItems = []
        updateRows()
    }

    private func executeCheckDelete(_ items: [WishlistItem]) async {
        do {
            let result = try await checkWishlistDeletionUseCase.invoke(items: items)

            if let deletion = (result as? AppResultSuccess<WishlistDeletion>)?.data {
                if deletion.affectedItems.isEmpty {
                    hideForUndo(items)
                } else {
                    uiState.deletion = deletion
                }
            } else {
                handleDeleteFailure(toError(result), ids: items.map(\.id))
            }
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
        }
        uiState.isDeleting = false
    }

    private func delete(_ ids: Set<Int64>) {
        let items = uiState.items.filter { ids.contains($0.id) }

        if !uiState.isDeleting && !items.isEmpty {
            commitDelete()
            uiState.isDeleting = true
            Task { await executeCheckDelete(items) }
        }
    }

    private func executeConfirmDelete(_ ids: [Int64]) async {
        let error = await executeDelete(ids)

        uiState.deletion = nil
        uiState.isDeleting = false
        if let error = error {
            handleDeleteFailure(error, ids: ids)
        } else {
            uiState.items.removeAll { ids.contains($0.id) }
            stopSelecting()
            updateRows()
            eventSubject.send(.showDeleted(count: ids.count, isUndoable: false))
        }
    }

    private func confirmDelete() {
        if let deletion = uiState.deletion, !uiState.isDeleting {
            uiState.isDeleting = true
            Task { await executeConfirmDelete(deletion.itemIds.map(\.int64Value)) }
        }
    }

    private func cancelDelete() {
        if !uiState.isDeleting {
            uiState.deletion = nil
        }
    }

    private func startSelecting() {
        if !uiState.rows.isEmpty {
            uiState.isSelecting = true
        }
    }

    private func stopSelecting() {
        uiState.isSelecting = false
        uiState.selectedIds = []
    }

    private func toggleSelection(id: Int64) {
        if uiState.selectedIds.remove(id) == nil {
            uiState.selectedIds.insert(id)
        }
    }

    private func handleSelection(_ action: WishlistAction) {
        // 지우는 중에 고른 상품을 바꾸면 화면과 실제로 지우는 상품이 달라진다.
        if !uiState.isDeleting {
            switch action {
            case .startSelecting:
                startSelecting()
            case .cancelSelecting:
                stopSelecting()
            case .toggleSelection(let id):
                toggleSelection(id: id)
            case .toggleSelectAll:
                uiState.selectedIds = uiState.isAllSelected ? [] : Set(uiState.rows.map(\.id))
            default:
                break
            }
        }
    }

    func onAction(_ action: WishlistAction) {
        switch action {
        case .clickRetry:
            load()
        case .clickSignIn:
            eventSubject.send(.presentSignInSheet)
        case .clickCapture:
            eventSubject.send(.navigateToCapture)
        case .clickMenu:
            eventSubject.send(.showMenuUnavailable)
        case .selectCategory(let category):
            uiState.selectedCategory = category
            updateRows()
        case .togglePinnedOnly:
            uiState.isPinnedOnly.toggle()
            updateRows()
        case .selectSort(let sort):
            uiState.sort = sort
            updateRows()
        case .clickPin(let id):
            togglePin(id: id)
        case .clickDelete(let id):
            delete([id])
        case .clickDeleteSelected:
            delete(uiState.selectedIds)
        case .confirmDelete:
            confirmDelete()
        case .cancelDelete:
            cancelDelete()
        case .clickUndoDelete:
            undoDelete()
        case .showItem(let id):
            loadImage(id: id)
        case .enterBackground:
            commitDelete()
        case .finishAuthenticating:
            Task { await executeFinishAuthenticating() }
        case .startSelecting, .cancelSelecting, .toggleSelection, .toggleSelectAll:
            handleSelection(action)
        }
    }

    init(
        getWishlistUseCase: GetWishlistUseCase,
        updateWishlistPinUseCase: UpdateWishlistPinUseCase,
        deleteWishlistItemsUseCase: DeleteWishlistItemsUseCase,
        checkWishlistDeletionUseCase: CheckWishlistDeletionUseCase,
        getCurrentUserUseCase: GetCurrentUserUseCase,
        observeCurrentUserUseCase: ObserveCurrentUserUseCase,
        wishlistListPolicy: WishlistListPolicy,
        priceSignalPolicy: PriceSignalPolicy,
        productImageStore: ProductImageStore,
        undoDuration: UInt64
    ) {
        self.getWishlistUseCase = getWishlistUseCase
        self.updateWishlistPinUseCase = updateWishlistPinUseCase
        self.deleteWishlistItemsUseCase = deleteWishlistItemsUseCase
        self.wishlistListPolicy = wishlistListPolicy
        self.priceSignalPolicy = priceSignalPolicy
        self.checkWishlistDeletionUseCase = checkWishlistDeletionUseCase
        self.getCurrentUserUseCase = getCurrentUserUseCase
        self.productImageStore = productImageStore
        self.undoDuration = undoDuration
        load()
        userSubscription = CurrentUserSubscription(
            observeCurrentUserUseCase: observeCurrentUserUseCase
        ) { [weak self] user in
            Task { @MainActor in self?.updateUser(user) }
        }
    }

    deinit {
        userSubscription?.cancel()
    }
}
