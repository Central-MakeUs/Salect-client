import Shared
import XCTest
@testable import Salect

final class KeychainAuthTokenStoreTests: XCTestCase {
    private let store = KeychainAuthTokenStore(account: "test.authTokens")

    private func makeTokens(_ accessToken: String) -> AuthTokens {
        AuthTokens(
            accessToken: accessToken,
            accessTokenExpiresAt: KotlinInstant.companion.parse(input: "2026-12-30T06:00:00.123Z"),
            refreshToken: "refresh",
            refreshTokenExpiresAt: KotlinInstant.companion.parse(input: "2027-01-29T05:30:00Z")
        )
    }

    private func loaded() throws -> AuthTokens? {
        try XCTUnwrap(store.load() as? AppResultSuccess<AuthTokens>).data
    }

    override func tearDown() {
        _ = store.clear()
        super.tearDown()
    }

    func test_저장한_토큰을_그대로_읽고_다시_저장하면_바꾼다() throws {
        XCTAssertNil(try loaded())
        XCTAssertTrue(store.save(tokens: makeTokens("first")) is AppResultSuccess<AuthTokens>)
        XCTAssertEqual(try loaded(), makeTokens("first"))
        XCTAssertTrue(store.save(tokens: makeTokens("second")) is AppResultSuccess<AuthTokens>)
        XCTAssertEqual(try loaded(), makeTokens("second"))
    }

    func test_지우면_남지_않는다() throws {
        _ = store.save(tokens: makeTokens("first"))
        XCTAssertTrue(store.clear() is AppResultSuccess<AuthTokens>)
        XCTAssertNil(try loaded())
    }
}
