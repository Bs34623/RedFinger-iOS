
import SwiftUI
import WebKit

struct ContentView: View {
    @State private var webView: WKWebView?
    @State private var isFullscreen = true
    @State private var report = ""

    var body: some View {
        ZStack(alignment: .topTrailing) {
            WebView(
                url: URL(string: "https://h5app.gc.com.cn/webapp/")!,
                webView: $webView
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

            VStack(alignment: .trailing, spacing: 8) {
                HStack(spacing: 10) {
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
                        isFullscreen.toggle()
                    } label: {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                    }

                    Button {
                        detect()
                    } label: {
                        Text("检测")
                    }
                }
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
                .padding(12)
                .background(.black.opacity(0.75))
                .clipShape(Capsule())

                if !report.isEmpty {
                    ScrollView {
                        Text(report)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.white)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(width: 290, height: 300)
                    .padding(8)
                    .background(.black.opacity(0.88))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(.top, 12)
            .padding(.trailing, 12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .statusBarHidden(true)
    }

    private func detect() {
        guard let webView = webView else {
            report = "WebView 尚未创建"
            return
        }

        let screenBounds =
            webView.window?.windowScene?.screen.bounds
            ?? UIScreen.main.bounds

        let webBounds = webView.bounds

        let nativeScale =
            webView.window?.windowScene?.screen.nativeScale
            ?? UIScreen.main.nativeScale

        let nativeReport = """
        iPhone屏幕尺寸:
        \(screenBounds.width) × \(screenBounds.height)

        原生像素比例:
        \(nativeScale)

        WKWebView尺寸:
        \(webBounds.width) × \(webBounds.height)

        """

        let script = """
        (() => JSON.stringify({
          screen: {
            width: screen.width,
            height: screen.height,
            dpr: devicePixelRatio
          },
          viewport: {
            width: innerWidth,
            height: innerHeight
          },
          visualViewport: {
            width: visualViewport.width,
            height: visualViewport.height,
            scale: visualViewport.scale
          }
        }, null, 2))();
        """

        webView.evaluateJavaScript(script) { result, error in
            DispatchQueue.main.async {
                if let error = error {
                    report = nativeReport +
                        "网页检测失败：\(error.localizedDescription)"
                } else {
                    report = nativeReport +
                        "网页尺寸：\n\(result as? String ?? "无结果")"
                }
            }
        }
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
