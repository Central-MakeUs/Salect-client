import Foundation
import Shared

struct CaptureItem: Identifiable {
    /// 같은 값의 상품이 한 캡처에 둘 있어도 구분되도록 id를 붙인다.
    struct Product: Identifiable {
        let id = UUID()

        let value: CapturedProduct
    }

    enum Result {
        case success(products: [Product], text: RecognizedText, capturedAt: Date?)
        case failure(AppError)
    }

    let id = UUID()

    let result: Result

    let elapsedSeconds: Double
}
