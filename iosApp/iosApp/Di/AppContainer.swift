import Foundation
import Shared

/// 플랫폼 구현을 모아 화면에 필요한 의존성을 조립한다.
@MainActor
final class AppContainer {
    /// 되돌리기 안내가 완전히 사라진 다음에 서버에서 지우도록 더 기다리는 시간
    private static let deletionMargin: UInt64 = 500_000_000

    private let sharedContainer: SharedContainer

    private let signInClient: SocialSignInClient

    private let productImageStore: ProductImageStore = ProductImageFileStore()

    private let appleNameStore: AppleNameStore = KeychainAppleNameStore()

    /// `Configuration/Local.xcconfig`에 적은 값. 파일이나 값이 없으면 빈 문자열이다.
    private static func configurationValue(_ key: String) -> String {
        Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
    }

    func makeEntryViewModel() -> EntryViewModel {
        EntryViewModel(getCurrentUserUseCase: GetCurrentUserUseCase(authRepository: sharedContainer.authRepository))
    }

    func makeSignInViewModel(savedProducts: [SignInProduct] = []) -> SignInViewModel {
        SignInViewModel(
            savedProducts: savedProducts,
            signInClient: signInClient,
            signInUseCase: SignInUseCase(authRepository: sharedContainer.authRepository)
        )
    }

    func makeTermsViewModel(ticket: SignUpTicket) -> TermsViewModel {
        TermsViewModel(
            ticket: ticket,
            getTermsUseCase: GetTermsUseCase(termsRepository: sharedContainer.termsRepository),
            signUpUseCase: SignUpUseCase(authRepository: sharedContainer.authRepository),
            termsAgreementPolicy: TermsAgreementPolicy(),
            appleNameStore: appleNameStore
        )
    }

    func makeCaptureViewModel() -> CaptureViewModel {
        CaptureViewModel(
            readCaptureUseCase: ReadCaptureUseCase(
                recognizer: OcrCaptureTextRecognizer(),
                timeReader: ExifCaptureTimeReader(),
                captureTextPolicy: CaptureTextPolicy(),
                rereadLinePolicy: RereadLinePolicy()
            ),
            captureCountPolicy: CaptureCountPolicy(),
            captureFileStore: CaptureTemporaryStore()
        )
    }

    func makeWishlistViewModel() -> WishlistViewModel {
        let repository = sharedContainer.wishlistRepository

        return WishlistViewModel(
            getWishlistUseCase: GetWishlistUseCase(wishlistRepository: repository),
            updateWishlistPinUseCase: UpdateWishlistPinUseCase(wishlistRepository: repository),
            deleteWishlistItemsUseCase: DeleteWishlistItemsUseCase(wishlistRepository: repository),
            checkWishlistDeletionUseCase: CheckWishlistDeletionUseCase(
                combinationRepository: sharedContainer.combinationRepository,
                wishlistDeletionPolicy: WishlistDeletionPolicy()
            ),
            getCurrentUserUseCase: GetCurrentUserUseCase(authRepository: sharedContainer.authRepository),
            observeCurrentUserUseCase: ObserveCurrentUserUseCase(authRepository: sharedContainer.authRepository),
            wishlistListPolicy: WishlistListPolicy(),
            priceSignalPolicy: PriceSignalPolicy(),
            productImageStore: productImageStore,
            undoDuration: SalectToast.undoDuration + Self.deletionMargin
        )
    }

    init() {
        sharedContainer = SharedContainer(
            apiHost: Self.configurationValue("API_HOST"),
            authTokenStore: KeychainAuthTokenStore()
        )
        signInClient = DefaultSocialSignInClient(
            appleClient: AppleSignInClient(nameStore: appleNameStore),
            kakaoClient: KakaoSignInClient(appKey: Self.configurationValue("KAKAO_NATIVE_APP_KEY"))
        )
    }
}
