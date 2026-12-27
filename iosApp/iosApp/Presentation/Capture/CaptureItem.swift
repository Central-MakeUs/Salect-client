import Foundation
import Shared

struct CaptureItem: Identifiable {
    /// 같은 값의 상품이 한 캡처에 둘 있어도 구분되도록 id를 붙인다.
    struct Product: Identifiable {
        let id = UUID()

        let value: CapturedProduct
    }

    let id = UUID()

    /// 읽기에 실패하면 nil이다.
    let reading: CaptureReading?

    let products: [Product]

    let elapsedSeconds: Double

    init(reading: CaptureReading?, elapsedSeconds: Double) {
        self.reading = reading
        self.products = (reading?.products ?? []).map(Product.init(value:))
        self.elapsedSeconds = elapsedSeconds
    }
}
