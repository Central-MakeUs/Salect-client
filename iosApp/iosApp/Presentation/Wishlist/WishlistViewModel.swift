import Combine
import os
import Shared

@MainActor
final class WishlistViewModel: ObservableObject {
    private let getWishlistUseCase: GetWishlistUseCase

    private let updateWishlistPinUseCase: UpdateWishlistPinUseCase

    private let deleteWishlistItemsUseCase: DeleteWishlistItemsUseCase

    private let wishlistListPolicy: WishlistListPolicy

    private let priceSignalPolicy: PriceSignalPolicy

    private let logger = Logger(subsystem: "com.salect.salect", category: "Wishlist")

    private let eventSubject = PassthroughSubject<WishlistEvent, Never>()
    var event: AnyPublisher<WishlistEvent, Never> { eventSubject.eraseToAnyPublisher() }

    /// 고정 요청을 보내고 답을 기다리는 상품. 답이 오기 전에 다시 눌러도 요청을 겹쳐 보내지 않는다.
    private var pinningIds: Set<Int64> = []

    @Published private(set) var uiState = WishlistUiState()

    private func toError(_ result: any AppResult) -> AppError {
        let error = (result as? AppResultFailure)?.error ?? AppErrorUnknown(cause: nil)
        let cause = error.cause?.message ?? "-"

        logger.error("위시리스트 요청 실패 \(error.code, privacy: .public): \(cause, privacy: .private)")
        return error
    }

    /// 로그인이 풀려 실패했으면 이유를 알리는 대신 로그인 시트를 띄운다.
    private func sendFailure(_ error: AppError, event: (AppError) -> WishlistEvent) {
        eventSubject.send(error is AppErrorUnauthorized ? .presentSignInSheet : event(error))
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

    private func executeLoad() async {
        do {
            let result = try await getWishlistUseCase.invoke()

            if let items = (result as? AppResultSuccess<NSArray>)?.data as? [WishlistItem] {
                uiState.items = items
                updateRows()
            } else {
                uiState.error = toError(result)
            }
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
        }
        uiState.isLoading = false
    }

    private func load() {
        if !uiState.isLoading {
            uiState.isLoading = true
            uiState.error = nil
            Task { await executeLoad() }
        }
    }

    private func executePin(_ item: WishlistItem) async {
        do {
            let result = try await updateWishlistPinUseCase.invoke(id: item.id, isPinned: !item.isPinned)

            if let updated = (result as? AppResultSuccess<WishlistItem>)?.data {
                uiState.items = uiState.items.map { $0.id == updated.id ? updated : $0 }
                updateRows()
            } else {
                sendFailure(toError(result)) { .showPinFailure($0) }
            }
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
        }
        pinningIds.remove(item.id)
    }

    private func togglePin(id: Int64) {
        if let item = uiState.items.first(where: { $0.id == id }), pinningIds.insert(id).inserted {
            Task { await executePin(item) }
        }
    }

    private func executeDelete(_ ids: Set<Int64>) async {
        do {
            let result = try await deleteWishlistItemsUseCase.invoke(ids: ids.map { KotlinLong(value: $0) })

            if result is AppResultFailure {
                sendFailure(toError(result)) { .showDeleteFailure($0) }
            } else {
                uiState.items.removeAll { ids.contains($0.id) }
                stopSelecting()
                updateRows()
            }
        } catch {
            // UseCase는 실패를 AppResult로 반환하므로 여기에는 취소만 도달한다.
        }
        uiState.isDeleting = false
    }

    private func delete(_ ids: Set<Int64>) {
        if !uiState.isDeleting && !ids.isEmpty {
            uiState.isDeleting = true
            Task { await executeDelete(ids) }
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
        case .startSelecting, .cancelSelecting, .toggleSelection, .toggleSelectAll:
            handleSelection(action)
        }
    }

    init(
        getWishlistUseCase: GetWishlistUseCase,
        updateWishlistPinUseCase: UpdateWishlistPinUseCase,
        deleteWishlistItemsUseCase: DeleteWishlistItemsUseCase,
        wishlistListPolicy: WishlistListPolicy,
        priceSignalPolicy: PriceSignalPolicy
    ) {
        self.getWishlistUseCase = getWishlistUseCase
        self.updateWishlistPinUseCase = updateWishlistPinUseCase
        self.deleteWishlistItemsUseCase = deleteWishlistItemsUseCase
        self.wishlistListPolicy = wishlistListPolicy
        self.priceSignalPolicy = priceSignalPolicy
        load()
    }
}
