/// 피그마 온보딩 모션의 시각(초)과 이동 거리.
enum OnboardingMotion {
    enum Real {
        static let keywordStart = 0.38

        static let portrait = SalectEntrance(start: 0.02, end: 0.57, offsetY: 14, scale: 1.025)

        static let example = SalectEntrance(start: 0.12, end: 0.42, offsetY: 5)

        static let coat = SalectEntrance(start: 0.14, end: 0.56, offsetY: 12, scale: 1.02)

        static let lowestRecordedPriceLabel = SalectEntrance(start: 0.25, end: 0.57, offsetY: 7)

        static let lowestRecordedPrice = SalectEntrance(start: 0.29, end: 0.61, offsetY: 7)

        static let currentPriceLabel = SalectEntrance(start: 0.34, end: 0.66, offsetY: 7)

        static let currentPrice = SalectEntrance(start: 0.38, end: 0.72, offsetY: 9)

        static let decreaseMarker = SalectEntrance(start: 0.54, end: 0.79)

        static let decreaseText = SalectEntrance(start: 0.51, end: 0.8, offsetY: 4)
    }

    enum Select {
        static let keywordStart = 0.4

        static let divider = SalectEntrance(start: 0.18, end: 0.59, offsetY: 6)

        static let budget = SalectEntrance(start: 0.52, end: 0.83, offsetY: 4)

        static let paymentLabel = SalectEntrance(start: 0.27, end: 0.6, offsetY: 5)

        static let paymentAmount = SalectEntrance(start: 0.31, end: 0.7, offsetY: 8)

        static let remainingBudget = SalectEntrance(start: 0.46, end: 0.78, offsetY: 4)

        static let meter = SalectEntrance(start: 0.38, end: 0.46)

        static let meterReveal = SalectEntrance(start: 0.43, end: 0.8)
    }

    enum Page {
        static let progress = SalectEntrance(start: 0, end: 0.22)

        static let signIn = SalectEntrance(start: 0.83, end: 1.15, offsetY: 4)
    }

    /// 키워드가 나타나는 때를 0으로 본 시각. 장면마다 `keywordStart`만큼 늦게 시작한다.
    enum Message {
        static let keyword = SalectEntrance(start: 0, end: 0.44, offsetY: 14)

        static let marker = SalectEntrance(start: 0.21, end: 0.47, scale: 0.8)

        static let title = SalectEntrance(start: 0.11, end: 0.53, offsetY: 12)

        static let description = SalectEntrance(start: 0.25, end: 0.64, offsetY: 7)
    }
}
