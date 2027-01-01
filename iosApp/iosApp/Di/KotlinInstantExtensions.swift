import Foundation
import Shared

extension KotlinInstant {
    static var now: KotlinInstant {
        KotlinInstant.companion.fromEpochMilliseconds(epochMilliseconds: Int64(Date().timeIntervalSince1970 * 1000))
    }
}
