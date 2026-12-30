import SwiftUI

/// 하단 바와 탭 화면을 담는 메인 화면.
struct MainView: View {
    let container: AppContainer

    let onNavigationAction: (NavigationAction) -> Void

    /// 홈 화면이 생기기 전까지는 위시리스트를 먼저 보여 준다.
    @State private var selectedTab = MainTab.wishlist

    @State private var isWishlistSelecting = false

    /// 상품을 고르는 동안에는 하단 바 자리에 삭제 버튼이 온다.
    private var isTabBarShown: Bool {
        !(selectedTab == .wishlist && isWishlistSelecting)
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                // 다른 탭에 다녀와도 목록과 스크롤 위치가 남도록 없애지 않고 숨긴다.
                WishlistView(
                    viewModel: container.makeWishlistViewModel(),
                    isSelecting: $isWishlistSelecting,
                    onNavigationAction: onNavigationAction
                )
                .opacity(selectedTab == .wishlist ? 1 : 0)
                .accessibilityHidden(selectedTab != .wishlist)
                if selectedTab != .wishlist {
                    SalectStateMessage(title: selectedTab.title, description: MainStrings.comingSoonDescription)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if isTabBarShown {
                SalectTabBar(
                    selectedTab: selectedTab,
                    onSelectTab: { selectedTab = $0 },
                    onClickCapture: { onNavigationAction(.navigateToCapture) }
                )
            }
        }
        .background(SalectColors.bgDefault.ignoresSafeArea())
    }
}
