import Combine
import Shared
import XCTest
@testable import Salect

@MainActor
final class WishlistViewModelTests: XCTestCase {
    private let networkFailure = AppResultFailure(error: AppErrorNetworkError(cause: nil))

    private var events: [WishlistEvent] = []

    private var cancellables: Set<AnyCancellable> = []

    private func makeViewModel(_ repository: FakeWishlistRepository) -> WishlistViewModel {
        let viewModel = WishlistViewModel(
            getWishlistUseCase: GetWishlistUseCase(wishlistRepository: repository),
            updateWishlistPinUseCase: UpdateWishlistPinUseCase(wishlistRepository: repository),
            deleteWishlistItemsUseCase: DeleteWishlistItemsUseCase(wishlistRepository: repository),
            wishlistListPolicy: WishlistListPolicy(),
            priceSignalPolicy: PriceSignalPolicy()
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

    private func loaded(_ repository: FakeWishlistRepository) async -> WishlistViewModel {
        let viewModel = makeViewModel(repository)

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

    func test_로그인이_풀려_고정에_실패하면_로그인을_띄운다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository)
        let requested = expectation(description: "로그인 요청")

        repository.pinResult = AppResultFailure(error: AppErrorUnauthorized(cause: nil))
        viewModel.event.first().sink { _ in requested.fulfill() }.store(in: &cancellables)
        viewModel.onAction(.clickPin(id: 3))
        await fulfillment(of: [requested], timeout: 5)

        if case .presentSignInSheet = events.first {} else { XCTFail("\(events)") }
    }

    func test_고른_상품을_지우면_목록에서_빼고_선택을_끝낸다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository)

        viewModel.onAction(.startSelecting)
        viewModel.onAction(.toggleSelectAll)
        XCTAssertTrue(viewModel.uiState.isAllSelected)
        viewModel.onAction(.toggleSelection(id: 5))
        viewModel.onAction(.toggleSelection(id: 4))
        viewModel.onAction(.clickDeleteSelected)
        XCTAssertTrue(viewModel.uiState.isDeleting)
        await wait(for: viewModel) { !$0.isDeleting }

        XCTAssertEqual(repository.deletedIds, [[1, 2, 3]])
        XCTAssertEqual(viewModel.uiState.rows.map(\.id), [5, 4])
        XCTAssertFalse(viewModel.uiState.isSelecting)
    }

    func test_지우지_못하면_선택을_유지하고_알린다() async {
        let repository = sampleRepository()
        let viewModel = await loaded(repository)

        repository.deleteResult = networkFailure
        viewModel.onAction(.startSelecting)
        viewModel.onAction(.toggleSelection(id: 1))
        viewModel.onAction(.clickDeleteSelected)
        viewModel.onAction(.toggleSelection(id: 2))
        await wait(for: viewModel) { !$0.isDeleting }

        XCTAssertEqual(viewModel.uiState.selectedIds, [1])
        XCTAssertEqual(viewModel.uiState.rows.count, 5)
        if case .showDeleteFailure = events.first {} else { XCTFail("\(events)") }
    }

    func test_화면에서_사라진_상품은_선택에서도_뺀다() async {
        let viewModel = await loaded(sampleRepository())

        viewModel.onAction(.startSelecting)
        viewModel.onAction(.toggleSelectAll)
        viewModel.onAction(.selectCategory(.top))

        XCTAssertEqual(viewModel.uiState.selectedIds, [2, 3])
    }
}
