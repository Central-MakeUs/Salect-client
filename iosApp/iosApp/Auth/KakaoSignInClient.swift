import Foundation
import KakaoSDKAuth
import KakaoSDKCommon
import KakaoSDKUser
import Shared
import UIKit

/// 카카오톡으로, 없으면 카카오계정 웹 로그인으로 ID 토큰을 받는다. 카카오 SDK는 이 파일에서만 쓴다.
@MainActor
final class KakaoSignInClient {
    /// 앱으로 돌아온 뒤 카카오톡의 응답 주소를 기다리는 시간
    private static let callbackTimeout: UInt64 = 1_000_000_000

    /// 카카오톡이 응답 주소로 앱을 열었는지
    private static var isCallbackReceived = false

    private let isConfigured: Bool

    private var returnTask: Task<Void, Never>?

    private var continuation: CheckedContinuation<SocialSignInResult, Never>?

    private func finish(_ result: SocialSignInResult) {
        continuation?.resume(returning: result)
        continuation = nil
        returnTask?.cancel()
        returnTask = nil
    }

    /// 카카오톡에서 로그인하지 않고 돌아오면 SDK가 알려 주지 않는다. 응답 주소 없이 앱이 다시 켜져 있으면 취소로 본다.
    private func cancelWhenReturnedWithoutCallback() {
        Self.isCallbackReceived = false
        returnTask = Task {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification) {
                try? await Task.sleep(nanoseconds: Self.callbackTimeout)
                if !Task.isCancelled && !Self.isCallbackReceived && UIApplication.shared.applicationState == .active {
                    finish(.cancelled)
                }
            }
        }
    }

    private func isCancelled(_ error: Error) -> Bool {
        switch error as? SdkError {
        case .ClientFailed(reason: .Cancelled, errorMessage: _), .AuthFailed(reason: .AccessDenied, errorInfo: _):
            return true
        default:
            return false
        }
    }

    private func toResult(token: OAuthToken?, error: Error?, nonce: String) -> SocialSignInResult {
        // 서버에 보낼 ID 토큰만 쓴다. SDK가 보안 저장소 밖에 저장한 카카오 토큰은 지운다(9장).
        TokenManager.manager.deleteToken()
        if let idToken = token?.idToken {
            return .success(SocialCredential(provider: .kakao, idToken: idToken, nonce: nonce), name: nil)
        } else if let error = error, isCancelled(error) {
            return .cancelled
        } else {
            let message = error.map { "\($0)" } ?? "Kakao ID token is missing"

            return .failure(AppErrorUnknown(cause: KotlinThrowable(message: message)))
        }
    }

    private func startSignIn(nonce: String) {
        let completion: (OAuthToken?, Error?) -> Void = { [weak self] token, error in
            Task { @MainActor in
                if let self = self {
                    self.finish(self.toResult(token: token, error: error, nonce: nonce))
                }
            }
        }

        if UserApi.isKakaoTalkLoginAvailable() {
            // UserApi.loginWithKakaoTalk은 받은 nonce를 넘기지 않아(2.9.1) 서버 검증에 실패하므로 아래 함수를 직접 부른다.
            cancelWhenReturnedWithoutCallback()
            AuthController.shared.authorizeWithTalk(nonce: nonce, completion: completion)
        } else {
            UserApi.shared.loginWithKakaoAccount(nonce: nonce, completion: completion)
        }
    }

    /// 카카오톡에서 앱으로 돌아온 주소면 로그인을 이어 간다.
    static func handle(_ url: URL) {
        if AuthApi.isKakaoTalkLoginUrl(url) {
            isCallbackReceived = true
            _ = AuthController.handleOpenUrl(url: url)
        }
    }

    func requestCredential() async -> SocialSignInResult {
        // 앞선 요청이 끝나지 않고 남아 있으면 정리한다.
        finish(.cancelled)
        if isConfigured {
            return await withCheckedContinuation { continuation in
                self.continuation = continuation
                startSignIn(nonce: UUID().uuidString)
            }
        } else {
            return .failure(AppErrorUnknown(cause: KotlinThrowable(message: "KAKAO_NATIVE_APP_KEY is empty")))
        }
    }

    init(appKey: String) {
        isConfigured = !appKey.isEmpty
        if isConfigured {
            KakaoSDK.initSDK(appKey: appKey)
        }
    }
}
