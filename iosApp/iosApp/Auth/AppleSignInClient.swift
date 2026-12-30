import AuthenticationServices
import Shared
import UIKit

/// Sign in with Apple로 ID 토큰을 받는다.
@MainActor
final class AppleSignInClient: NSObject {
    private let nameStore: AppleNameStore

    private var continuation: CheckedContinuation<SocialSignInResult, Never>?

    private var nonce = ""

    private func finish(_ result: SocialSignInResult) {
        continuation?.resume(returning: result)
        continuation = nil
    }

    private func toResult(_ authorization: ASAuthorization) -> SocialSignInResult {
        if let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
           let idToken = credential.identityToken.flatMap({ String(data: $0, encoding: .utf8) }) {
            nameStore.save(credential.fullName, userId: credential.user)
            return .success(
                SocialCredential(provider: .apple, idToken: idToken, nonce: nonce),
                name: nameStore.load(userId: credential.user)
            )
        } else {
            return .failure(AppErrorUnknown(cause: KotlinThrowable(message: "Apple ID token is missing")))
        }
    }

    private func toResult(_ error: Error) -> SocialSignInResult {
        if (error as? ASAuthorizationError)?.code == .canceled {
            return .cancelled
        } else {
            return .failure(AppErrorUnknown(cause: KotlinThrowable(message: "\(error)")))
        }
    }

    func requestCredential() async -> SocialSignInResult {
        let request = ASAuthorizationAppleIDProvider().createRequest()
        let controller = ASAuthorizationController(authorizationRequests: [request])

        // 앞선 요청이 끝나지 않고 남아 있으면 정리한다.
        finish(.cancelled)
        nonce = UUID().uuidString
        request.requestedScopes = [.fullName]
        request.nonce = nonce
        controller.delegate = self
        controller.presentationContextProvider = self
        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            controller.performRequests()
        }
    }

    init(nameStore: AppleNameStore) {
        self.nameStore = nameStore
    }
}

extension AppleSignInClient: ASAuthorizationControllerDelegate {
    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        finish(toResult(authorization))
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        finish(toResult(error))
    }
}

extension AppleSignInClient: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.windows.first(where: \.isKeyWindow) }
            .first ?? ASPresentationAnchor()
    }
}
