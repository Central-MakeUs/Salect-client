import UIKit

/// 서비스 소개 그림에 쓰는 고정된 예시 값. 계산 결과가 아니라 시안에 적힌 값을 그대로 옮긴 것이다.
enum OnboardingSample {
    struct Item: Identifiable {
        let id: String

        let name: String

        let price: Int64

        let imageName: String
    }

    static let portraitImageName = "OnboardingPortrait"

    static let coat = Item(id: "coat", name: OnboardingStrings.coat, price: 139_000, imageName: "OnboardingCoat")

    static let items = [
        coat,
        Item(id: "knit", name: OnboardingStrings.knit, price: 59_000, imageName: "OnboardingKnit"),
        Item(id: "bag", name: OnboardingStrings.bag, price: 69_000, imageName: "OnboardingBag")
    ]

    static let lowestRecordedPrice: Int64 = 152_000

    static let discountRate: Int32 = 9

    static let expectedPaymentAmount: Int64 = 267_000

    static let budget: Int64 = 300_000

    static let remainingBudget: Int64 = 33_000

    static let usedBudgetRatio = 0.89

    /// 소개 사진이 Assets에 아직 없으면 로딩 상태로 둔다. 같은 이름으로 사진을 넣으면 바로 나온다.
    static func imageState(named name: String) -> SalectProductImageState {
        UIImage(named: name).map(SalectProductImageState.loaded) ?? .loading
    }
}
