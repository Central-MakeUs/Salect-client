import SafariServices
import SwiftUI

/// 앱 안에서 웹 페이지를 보여 준다. `http`와 `https` 주소만 열 수 있다.
struct SalectSafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}
