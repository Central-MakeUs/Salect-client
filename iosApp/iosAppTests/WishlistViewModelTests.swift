import Combine
import Shared
import XCTest
@testable import Salect

@MainActor
final class WishlistViewModelTests: XCTestCase {
    private let authRepository = FakeAuthRepository()

    private let combinationRepository = FakeCombinationRepository()

    private let productImageStore = FakeProductImageStore()

    private let networkFailure = AppResultFailure(error: AppErrorNetworkError(cause: nil))

    private var events: [WishlistEvent] = []

    private var cancellables: Set<AnyCancellable> = []

    private func makeViewModel(_ repository: FakeWishlistRepository, undoDuration: UInt64) -> WishlistViewModel {
        let viewModel = WishlistViewModel(
            getWishlistUseCase: GetWishlistUseCase(wishlistRepository: repository),
            updateWishlistPinUseCase: UpdateWishlistPinUseCase(wishlistRepository: repository),
            deleteWishlistItemsUseCase: DeleteWishlistItemsUseCase(wishlistRepository: repository),
            checkWishlistDeletionUseCase: CheckWishlistDeletionUseCase(
                combinationRepository: combinationRepository,
                wishlistDeletionPolicy: WishlistDeletionPolicy()
            ),
            getCurrentUserUseCase: GetCurrentUserUseCase(authRepository: authRepository),
            observeCurrentUserUseCase: ObserveCurrentUserUseCase(authRepository: authRepository),
            wishlistListPolicy: WishlistListPolicy(),
            priceSignalPolicy: PriceSignalPolicy(),
            productImageStore: productImageStore,
            undoDuration: undoDuration
        )

        viewModel.event.sink { [weak self] in self?.events.append($0) }.store(in: &cancellables)
        return viewModel
    }

    private func wait(for viewModel: WishlistViewModel, until condition: @escaping (WishlistUiState) -> Bool) async {
        let finished = expectation(description: "상태 변경")

        viewModel.$uiState.first(where: condition).sink { _ in finished.fulfill() }.store(in: &cancellables)
        await fulfillment(of: [finished], timeout: 5)
        // 상태를 바꾼 직후 보내는 event까지 기다린다.
        await Task.yield()
    }

    /// 상태로 드러나지 않는 서버 요청을 기다린다.
    private func waitUntil(_ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(5)

        while !condition() && Date() < deadline {
            try? await Task.sleep(nanoseconds: 5_000_000)
        }
        XCTAssertTrue(condition())
    }

    private func loaded(
        _ repository: FakeWishlistRepository,
        undoDuration: UInt64 = 60_000_000_000
    ) async -> WishlistViewModel {
        let viewModel = makeViewModel(repository, undoDuration: undoDuration)

        XCTAssertTrue(viewModel.uiState.isLoading)
        await wait(for: viewModel) { !$0.isLoading }
        return viewModel
    }

    private func sampleRepository() -> FakeWishlistRepository {
        FakeWishlistRepository(itemsResult: AppResultSuccess<NSArray>(data: WishlistSample.items as NSArray))
    }

    func test_불러오면_고정_상품을_먼저_보여_준다() async {
        let viewModel = await loaded(sampleRepository())

        XCTAssertNil(viewModel.uiState.error)
        XCTAssertEqual(viewModel.uiState.rows.map(\.id), [5, 4, 3, 2, 1])
        XCTAssertEqual(viewModel.uiState.rows.map(\.signal), [.lower, .lowest, .higher, .insufficient, .insufficient])
        XCTAssertEqual(viewModel.uiState.pinnedCount, 2)
    }

    func test_담은_상품이_없으면_빈_상태가_된다() async {
        let viewModel = await loaded(FakeWishlistRepository(itemsResult: AppResultSuccess<NSArray>(data: [])))

        XCTAssertNil(viewModel.uiState.error)
        XCTAssertTrue(viewModel.uiState.items.isEmpty)
        viewModel.onAction(.startSelecting)
        XCTAssertFalse(viewModel.uiState.isSelecting)
    }

    func test_불러오지_못하면_다시_시도할_수_있다() async {
        let repository = FakeWishlistRepository(itemsResult: networkFailure)
        let viewModel = await loaded(repository)

        XCTAssertTrue(viewModel.uiState.error is AppErrorNetworkError)

        repository.itemsResult = AppResultSuccess<NSArray>(data: WishlistSample.items as NSArray)
        viewModel.onAction(.clickRetry)
        XCTAssertTrue(viewModel.uiState.isLoading)
        await wait(for: viewModel) { !$0.isLoading }
        XCTAssertNil(viewModel.uiState.error)
        XCTAssertEqual(viewModel.uiState.rows.count, 5)
    }

    func test_분류와_고정_여부로_거르고_정렬한다() async {
        let viewModel = await loaded(sampleRepository())

        viewModel.onAction(.selectCategory(.top))
        XCTAssertEqual(viewModel.uiState.rows.map(\.id), [3, 2])
        viewModel.onAction(.selectSort(.lowestPrice))
        XCTAssertEqual(viewModel.uiState.rows.map(\.id), [2, 3])
        viewModel.onAction(.selectCategory(nil))
        viewModel.onAction(.togglePinnedOnly)
        XCTAssertEqual(viewModel.uiState.rows.map(\.id), [4, 5])
    }

    func test_고정을_누르면_바뀐_상품으로_바꾼다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository)

        // 서버는 고정된 상품을 돌려준다.
        repository.pinResult = AppResultSuccess<WishlistItem>(data: WishlistSample.pinnedHoodie)
        viewModel.onAction(.clickPin(id: 3))
        viewModel.onAction(.clickPin(id: 3))
        await wait(for: viewModel) { $0.pinnedCount == 3 }

        XCTAssertEqual(repository.pinRequests, [true])
        XCTAssertTrue(events.isEmpty)
    }

    func test_고정에_실패하면_그대로_두고_알린다() async {
        let viewModel = await loaded(sampleRepository())
        let failed = expectation(description: "실패 알림")

        viewModel.event.first().sink { _ in failed.fulfill() }.store(in: &cancellables)
        viewModel.onAction(.clickPin(id: 3))
        await fulfillment(of: [failed], timeout: 5)

        XCTAssertEqual(viewModel.uiState.pinnedCount, 2)
        if case .showPinFailure = events.first {} else { XCTFail("\(events)") }
    }

    func test_로그인이_풀려_고정에_실패하면_로그인한_뒤_한_번만_다시_한다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository)

        await waitUntil { authRepository.users.isObserved }
        repository.pinResult = AppResultFailure(error: AppErrorUnauthorized(cause: nil))
        viewModel.onAction(.clickPin(id: 3))
        await wait(for: viewModel) { $0.error is AppErrorUnauthorized }
        XCTAssertTrue(viewModel.uiState.items.isEmpty)
        if case .presentSignInSheet = events.first {} else { XCTFail("\(events)") }

        authRepository.users.send(.guest)
        repository.pinResult = AppResultSuccess<WishlistItem>(data: WishlistSample.pinnedHoodie)
        authRepository.users.send(.member)
        await wait(for: viewModel) { $0.pinnedCount == 3 }
        XCTAssertEqual(repository.pinRequests, [true, true])
        XCTAssertEqual(events.count, 1)

        viewModel.onAction(.clickRetry)
        await wait(for: viewModel) { !$0.isLoading }
        XCTAssertEqual(repository.pinRequests.count, 2)
    }

    func test_로그인을_그만두면_하려던_일을_버린다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository)

        repository.pinResult = AppResultFailure(error: AppErrorUnauthorized(cause: nil))
        viewModel.onAction(.clickPin(id: 3))
        await wait(for: viewModel) { $0.error is AppErrorUnauthorized }

        authRepository.currentUserResult = AppResultSuccess<CurrentUser>(data: .guest)
        viewModel.onAction(.finishAuthenticating)
        await waitUntil { authRepository.currentUserRequestCount == 1 }
        await Task.yield()
        viewModel.onAction(.clickRetry)
        await wait(for: viewModel) { !$0.isLoading && $0.error == nil }
        XCTAssertEqual(repository.pinRequests.count, 1)
    }

    func test_로그인이_끝나면_목록을_비운다() async {
        let viewModel = await loaded(sampleRepository())

        await waitUntil { authRepository.users.isObserved }
        authRepository.users.send(.guest)
        await wait(for: viewModel) { $0.error is AppErrorUnauthorized }
        XCTAssertTrue(viewModel.uiState.rows.isEmpty)
    }

    func test_조합에_없는_상품은_바로_빼고_되돌릴_시간이_지나면_서버에서_지운다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository, undoDuration: 50_000_000)

        viewModel.onAction(.startSelecting)
        viewModel.onAction(.toggleSelectAll)
        XCTAssertTrue(viewModel.uiState.isAllSelected)
        viewModel.onAction(.toggleSelection(id: 5))
        viewModel.onAction(.toggleSelection(id: 4))
        viewModel.onAction(.clickDeleteSelected)
        XCTAssertTrue(viewModel.uiState.isDeleting)
        await wait(for: viewModel) { !$0.isDeleting }

        XCTAssertEqual(viewModel.uiState.rows.map(\.id), [5, 4])
        XCTAssertFalse(viewModel.uiState.isSelecting)
        if case .showDeleted(count: 3, isUndoable: true) = events.first {} else { XCTFail("\(events)") }
        XCTAssertTrue(repository.deletedIds.isEmpty)
        await waitUntil { productImageStore.removedIds.count == 3 }
        XCTAssertEqual(repository.deletedIds, [[1, 2, 3]])
    }

    func test_되돌리면_서버에서_지우지_않는다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository, undoDuration: 50_000_000)

        viewModel.onAction(.clickDelete(id: 3))
        await wait(for: viewModel) { !$0.isDeleting }
        viewModel.onAction(.clickUndoDelete)
        XCTAssertEqual(viewModel.uiState.rows.map(\.id), [5, 4, 3, 2, 1])
        try? await Task.sleep(nanoseconds: 150_000_000)
        XCTAssertTrue(repository.deletedIds.isEmpty)
    }

    func test_앱을_나가거나_다른_상품을_지우면_앞서_지운_상품을_바로_지운다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository)

        viewModel.onAction(.clickDelete(id: 3))
        await wait(for: viewModel) { !$0.isDeleting }
        viewModel.onAction(.clickDelete(id: 2))
        await waitUntil { repository.deletedIds == [[3]] }
        await wait(for: viewModel) { !$0.isDeleting }
        viewModel.onAction(.enterBackground)
        await waitUntil { repository.deletedIds == [[3], [2]] }
        viewModel.onAction(.clickUndoDelete)
        XCTAssertEqual(viewModel.uiState.rows.map(\.id), [5, 4, 1])
    }

    func test_서버에서_지우지_못하면_목록에_되돌리고_알린다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository)

        repository.deleteResult = networkFailure
        viewModel.onAction(.clickDelete(id: 3))
        await wait(for: viewModel) { !$0.isDeleting }
        viewModel.onAction(.enterBackground)
        await wait(for: viewModel) { $0.rows.count == 5 }
        if case .showDeleteFailure = events.last {} else { XCTFail("\(events)") }
        XCTAssertTrue(productImageStore.removedIds.isEmpty)
    }

    func test_저장한_조합에_든_상품은_확인한_뒤에_지운다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository)

        combinationRepository.result = FakeCombinationRepository.saved(itemIds: [3, 5])
        viewModel.onAction(.clickDelete(id: 3))
        await wait(for: viewModel) { !$0.isDeleting }
        XCTAssertEqual(viewModel.uiState.deletion?.affectedItems.map(\.item.id), [3])
        XCTAssertEqual(viewModel.uiState.rows.count, 5)

        viewModel.onAction(.cancelDelete)
        XCTAssertNil(viewModel.uiState.deletion)
        XCTAssertTrue(repository.deletedIds.isEmpty)

        viewModel.onAction(.clickDelete(id: 3))
        await wait(for: viewModel) { !$0.isDeleting }
        viewModel.onAction(.confirmDelete)
        viewModel.onAction(.confirmDelete)
        await wait(for: viewModel) { !$0.isDeleting }
        await Task.yield()
        XCTAssertEqual(repository.deletedIds, [[3]])
        XCTAssertEqual(viewModel.uiState.rows.map(\.id), [5, 4, 2, 1])
        if case .showDeleted(count: 1, isUndoable: false) = events.last {} else { XCTFail("\(events)") }
    }

    func test_조합을_확인하지_못하면_지우지_않고_선택을_유지한다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository)

        combinationRepository.result = networkFailure
        viewModel.onAction(.startSelecting)
        viewModel.onAction(.toggleSelection(id: 1))
        viewModel.onAction(.clickDeleteSelected)
        viewModel.onAction(.toggleSelection(id: 2))
        await wait(for: viewModel) { !$0.isDeleting }

        XCTAssertEqual(viewModel.uiState.selectedIds, [1])
        XCTAssertEqual(viewModel.uiState.rows.count, 5)
        XCTAssertTrue(repository.deletedIds.isEmpty)
        if case .showDeleteFailure = events.first {} else { XCTFail("\(events)") }
    }

    func test_저장한_사진이_있으면_보여_주고_없으면_기본_이미지를_쓴다() async {
        let viewModel = await loaded(sampleRepository())

        productImageStore.images = [3: UIImage()]
        viewModel.onAction(.showItem(id: 3))
        viewModel.onAction(.showItem(id: 2))
        await wait(for: viewModel) { uiState in
            if case .loaded = uiState.images[3], case .unavailable = uiState.images[2] {
                return true
            } else {
                return false
            }
        }
    }

    func test_화면에서_사라진_상품은_선택에서도_뺀다() async {
        let viewModel = await loaded(sampleRepository())

        viewModel.onAction(.startSelecting)
        viewModel.onAction(.toggleSelectAll)
        viewModel.onAction(.selectCategory(.top))

        XCTAssertEqual(viewModel.uiState.selectedIds, [2, 3])
    }
}
