import SwiftUI

extension View {
    func salectEntrance(_ entrance: SalectEntrance) -> some View {
        modifier(SalectEntranceModifier(entrance: entrance))
    }
}
