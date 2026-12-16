
import SwiftUI
import WebKit

struct ContentView: View {
    @State private var webView: WKWebView?
    @State private var isFullscreen = true
    @State private var report = "尚未检测"

    var body: some View {
        ZStack(alignment: .topTrailing) {
            WebView(
                url: URL(string: "https://h5app.gc.com.cn/webapp/")!,
                webView: $webView
            )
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
                        withAnimation {
                            isFullscreen.toggle()
                        }
                    } label: {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                    }

                    Button {
                        detectPlayer()
                    } label: {
                        Text("检测")
                    }
                }
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
                .padding(12)
                .background(.black.opacity(0.75))
                .clipShape(Capsule())

                if !report.isEmpty && report != "尚未检测" {
                    Text(report)
                        .font(.system(size: 11))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(.black.opacity(0.8))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .frame(maxWidth: 260, alignment: .trailing)
                }
            }
            .padding(.top, 12)
            .padding(.trailing, 12)
        }
        .ignoresSafeArea()
        .statusBarHidden(true)
    }

    private func detectPlayer() {
        let script = """
        (() => {
          const els = [...document.querySelectorAll('video, canvas, iframe')];
          const data = els.map((el, i) => {
            const r = el.getBoundingClientRect();
            return `${el.tagName} ${i}: ${Math.round(r.width)}×${Math.round(r.height)} top=${Math.round(r.top)}`;
          });
          return `网页: ${innerWidth}×${innerHeight}\\n` +
                 (data.length ? data.join('\\n') : '没有找到 video/canvas/iframe');
        })();
        """

        webView?.evaluateJavaScript(script) { result, error in
            DispatchQueue.main.async {
                if let error = error {
                    report = "检测失败：\(error.localizedDescription)"
                } else {
                    report = result as? String ?? "没有检测结果"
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

        let view = WKWebView(frame: .zero, configuration: configuration)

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

    func updateUIView(_ webView: WKWebView, context: Context) {
    }
}
