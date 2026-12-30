import SwiftUI

/// iOS 15와 16 이상에서 같은 push/pop을 제공하는 네비게이션 래퍼. 시스템 내비게이션 바는 숨긴다.
struct NavigationStackCompat<Root: View, Destination: View>: View {
    @Binding var path: [Route]

    @ViewBuilder let root: () -> Root

    @ViewBuilder let destination: (Route) -> Destination

    var body: some View {
        if #available(iOS 16, *) {
            NavigationStack(path: $path) {
                root()
                    .navigationBarHidden(true)
                    .navigationDestination(for: Route.self) { route in
                        destination(route)
                            .navigationBarHidden(true)
                    }
            }
        } else {
            NavigationView {
                root()
                    .navigationBarHidden(true)
                    .background(NavigationPathLink(path: $path, depth: 0, destination: destination))
            }
            .navigationViewStyle(.stack)
        }
    }
}

/// iOS 15에서 `path`의 `depth`번째 화면을 여는 보이지 않는 링크. 열린 화면이 다음 깊이의 링크를 갖는다.
private struct NavigationPathLink<Destination: View>: View {
    @Binding var path: [Route]

    let depth: Int

    let destination: (Route) -> Destination

    /// 뒤로 가는 동안 `path`에서 먼저 빠진 화면을 계속 그리기 위해 기억한다.
    @State private var lastRoute: Route?

    private var route: Route? {
        path.indices.contains(depth) ? path[depth] : lastRoute
    }

    private var isActive: Binding<Bool> {
        Binding(
            get: { path.count > depth },
            set: { isActive in
                if !isActive && path.count > depth {
                    path.removeLast(path.count - depth)
                }
            }
        )
    }

    var body: some View {
        NavigationLink(isActive: isActive) {
            if let route = route {
                destination(route)
                    .navigationBarHidden(true)
                    .background(NavigationPathLink(path: $path, depth: depth + 1, destination: destination))
            }
        } label: {
            EmptyView()
        }
        .accessibilityHidden(true)
        .onChange(of: path) { newPath in
            if newPath.indices.contains(depth) {
                lastRoute = newPath[depth]
            }
        }
    }
}
