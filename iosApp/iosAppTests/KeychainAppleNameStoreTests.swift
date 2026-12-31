import XCTest
@testable import Salect

final class KeychainAppleNameStoreTests: XCTestCase {
    private let store = KeychainAppleNameStore(account: "test.appleName")

    private var fullName: PersonNameComponents {
        var components = PersonNameComponents()

        components.givenName = "Kim"
        return components
    }

    override func tearDown() {
        store.clear()
        super.tearDown()
    }

    func test_이름이_비어_와도_처음_받은_이름을_남긴다() {
        store.save(fullName, userId: "a")
        store.save(nil, userId: "a")
        store.save(PersonNameComponents(), userId: "a")
        XCTAssertEqual(store.load(userId: "a"), "Kim")
    }

    func test_다른_계정의_이름은_쓰지_않고_지우면_남지_않는다() {
        store.save(fullName, userId: "a")
        XCTAssertNil(store.load(userId: "b"))
        store.clear()
        XCTAssertNil(store.load(userId: "a"))
    }
}
