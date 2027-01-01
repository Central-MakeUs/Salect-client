import Shared
import XCTest
@testable import Salect

final class ProductImageFileStoreTests: XCTestCase {
    private let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("ProductImageFileStoreTests-\(UUID().uuidString)", isDirectory: true)

    private var store: ProductImageFileStore { ProductImageFileStore(directory: directory) }

    private func image(width: CGFloat, height: CGFloat) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: width, height: height)).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    override func tearDownWithError() throws {
        if FileManager.default.fileExists(atPath: directory.path) {
            try FileManager.default.removeItem(at: directory)
        }
        try super.tearDownWithError()
    }

    func test_저장한_사진을_상품_id로_찾는다() async throws {
        let result = await store.save(image(width: 400, height: 500), itemId: 7)
        let loaded = await store.load(itemId: 7)
        let missing = await store.load(itemId: 8)

        XCTAssertFalse(result is AppResultFailure)
        XCTAssertEqual(loaded?.size, CGSize(width: 216, height: 270))
        XCTAssertNil(missing)
        XCTAssertEqual(try directory.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
    }

    func test_큰_사진은_줄여서_저장한다() async throws {
        _ = await store.save(image(width: 2000, height: 1000), itemId: 7)
        let saved = UIImage(contentsOfFile: directory.appendingPathComponent("7.jpg").path)

        XCTAssertEqual(saved?.size, CGSize(width: 1080, height: 540))
    }

    func test_지운_상품의_사진만_없앤다() async {
        _ = await store.save(image(width: 10, height: 10), itemId: 7)
        _ = await store.save(image(width: 10, height: 10), itemId: 8)
        await store.remove(itemIds: [7, 9])
        let removed = await store.load(itemId: 7)
        let kept = await store.load(itemId: 8)

        XCTAssertNil(removed)
        XCTAssertNotNil(kept)
    }
}
