import Foundation
import Shared

/// 로그인 토큰을 키체인에 둔다.
final class KeychainAuthTokenStore: AuthTokenStore {
    /// 만료 시각은 1970년부터 센 밀리초로 둔다.
    private struct StoredTokens: Codable {
        let accessToken: String

        let accessTokenExpiresAt: Int64

        let refreshToken: String

        let refreshTokenExpiresAt: Int64
    }

    private let item: KeychainItem

    private func toResult(_ action: () throws -> AuthTokens?) -> any AppResult {
        do {
            return AppResultSuccess<AuthTokens>(data: try action())
        } catch {
            // 토큰이 섞이지 않게 오류 종류만 남긴다.
            return AppResultFailure(error: AppErrorUnknown(cause: KotlinThrowable(message: "Keychain: \(error)")))
        }
    }

    func save(tokens: AuthTokens) -> any AppResult {
        toResult {
            try item.save(
                JSONEncoder().encode(
                    StoredTokens(
                        accessToken: tokens.accessToken,
                        accessTokenExpiresAt: tokens.accessTokenExpiresAt.toEpochMilliseconds(),
                        refreshToken: tokens.refreshToken,
                        refreshTokenExpiresAt: tokens.refreshTokenExpiresAt.toEpochMilliseconds()
                    )
                )
            )
            return nil
        }
    }

    func load() -> any AppResult {
        toResult {
            try item.load()
                .map { try JSONDecoder().decode(StoredTokens.self, from: $0) }
                .map {
                    AuthTokens(
                        accessToken: $0.accessToken,
                        accessTokenExpiresAt: KotlinInstant.companion.fromEpochMilliseconds(epochMilliseconds: $0.accessTokenExpiresAt),
                        refreshToken: $0.refreshToken,
                        refreshTokenExpiresAt: KotlinInstant.companion.fromEpochMilliseconds(epochMilliseconds: $0.refreshTokenExpiresAt)
                    )
                }
        }
    }

    func clear() -> any AppResult {
        toResult {
            try item.remove()
            return nil
        }
    }

    init(account: String = "authTokens") {
        item = KeychainItem(account: account)
    }
}
