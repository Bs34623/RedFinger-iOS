
import SwiftUI
import WebKit

struct ContentView: View {
    @State private var webView: WKWebView?
    @State private var isFullscreen = true

    var body: some View {
        ZStack(alignment: .topTrailing) {
            WebView(
                url: URL(string: "https://h5app.gc.com.cn/webapp/")!,
                webView: $webView
            )
            .ignoresSafeArea()

            HStack(spacing: 12) {
                if !isFullscreen {
                    Button {
                        webView?.goBack()
                    } label: {
                        Image(systemName: "chevron.left")
                    }

                    Button {
                        webView?.reload()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }

                Button {
                    withAnimation {
                        isFullscreen.toggle()
                    }
                } label: {
                    Image(systemName: isFullscreen
                          ? "arrow.down.right.and.arrow.up.left"
                          : "arrow.up.left.and.arrow.down.right")
                }
            }
            .font(.system(size: 17, weight: .bold))
            .foregroundColor(.white)
            .padding(12)
            .background(.black.opacity(0.65))
            .clipShape(Capsule())
            .padding(.top, 12)
            .padding(.trailing, 12)
        }
        .ignoresSafeArea()
        .statusBarHidden(true)
    }
}

struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var webView: WKWebView?

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()

        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let view = WKWebView(
            frame: .zero,
            configuration: configuration
        )

        view.isUserInteractionEnabled = true
        view.isMultipleTouchEnabled = true

        view.scrollView.isScrollEnabled = true
        view.scrollView.bounces = false
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.scrollView.delaysContentTouches = false
        view.scrollView.canCancelContentTouches = false

        view.allowsBackForwardNavigationGestures = true

        // 允许网页按照 iPhone 屏幕尺寸布局
        view.scrollView.contentInset = .zero
        view.scrollView.minimumZoomScale = 1.0
        view.scrollView.maximumZoomScale = 1.0
        view.scrollView.zoomScale = 1.0

        // 加载网页
        view.load(URLRequest(url: url))

        DispatchQueue.main.async {
            self.webView = view
        }

        return view
    }

    func updateUIView(
        _ webView: WKWebView,
        context: Context
    ) {
    }
}
