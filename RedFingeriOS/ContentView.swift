
import SwiftUI
import WebKit

struct ContentView: View {
    var body: some View {
        WebView(url: URL(string: "https://h5app.gc.com.cn/webapp/")!)
            .ignoresSafeArea()
            .statusBarHidden(true)
    }
}

struct WebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()

        // 使用默认网站数据存储，保留 Cookie
        configuration.websiteDataStore = .default()

        // 允许网页内播放视频
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(
            frame: .zero,
            configuration: configuration
        )

        // 触摸设置
        webView.isUserInteractionEnabled = true
        webView.isMultipleTouchEnabled = true

        // 页面滚动设置
        webView.scrollView.isScrollEnabled = true
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.delaysContentTouches = false
        webView.scrollView.canCancelContentTouches = false

        // 网页导航设置
        webView.allowsBackForwardNavigationGestures = true

        // 加载红手指网页
        webView.load(URLRequest(url: url))

        return webView
    }

    func updateUIView(
        _ webView: WKWebView,
        context: Context
    ) {
    }
}
