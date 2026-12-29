import SwiftUI
import WebKit

/// 网页嗅探播放：用 WKWebView 打开原始页面或解析线路页面，
/// 注入脚本钩住 XHR / fetch / video 标签，捕获 m3u8 / mp4 / flv 地址后交给 AVPlayer。
struct WebPlayerView: View {
    let request: WebRequest
    var onFound: (String) -> Void
    var onClose: () -> Void

    @State private var status = "正在加载页面…"
    @State private var captured = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            SniffWebView(
                urlString: request.url,
                onStatus: { text in
                    if !captured { status = text }
                },
                onFound: { url in
                    guard !captured else { return }
                    captured = true
                    status = "已捕获媒体地址，正在切换播放…"
                    onFound(url)
                }
            )
            .ignoresSafeArea(edges: .bottom)

            HStack(spacing: 10) {
                Button {
                    onClose()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(9)
                        .background(Color.black.opacity(0.6))
                        .clipShape(Circle())
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(request.title)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(status)
                        .font(.caption2)
                        .foregroundColor(captured ? Palette.accent : .white.opacity(0.72))
                        .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
        }
        .preferredColorScheme(.dark)
    }
}

struct SniffWebView: UIViewRepresentable {
    let urlString: String
    var onStatus: (String) -> Void
    var onFound: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        // 不让页面自动播放音视频：嗅探只需要拿到地址，页面里一旦自动解码 4K 视频会吃光内存导致 App 被系统杀进程（闪退）
        configuration.mediaTypesRequiringUserActionForPlayback = [.all]
        let script = WKUserScript(source: SniffWebView.hookJS, injectionTime: .atDocumentStart, forMainFrameOnly: false)
        configuration.userContentController.addUserScript(script)

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        context.coordinator.webView = webView
        context.coordinator.startTimer()

        if let url = HTTP.makeURL(urlString) {
            webView.load(URLRequest(url: url))
        } else {
            onStatus("无效的页面地址")
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        coordinator.stopTimer()
        uiView.stopLoading()
        uiView.configuration.userContentController.removeAllUserScripts()
    }

    /// 页面注入脚本：监听 XHR / fetch / video，把媒体地址收集到 window.__tbx
    static let hookJS = #"""
    (function(){
      window.__tbx = window.__tbx || [];
      function push(u){
        try {
          if (!u) return;
          u = String(u);
          if (/m3u8|\.mp4|\.flv/i.test(u) && u.indexOf('http') === 0) {
            if (window.__tbx.indexOf(u) < 0) window.__tbx.push(u);
          }
        } catch(e) {}
      }
      window.__tbxPush = push;
      try {
        var _open = XMLHttpRequest.prototype.open;
        XMLHttpRequest.prototype.open = function(m, u){ push(u); return _open.apply(this, arguments); };
        if (window.fetch) {
          var _fetch = window.fetch;
          window.fetch = function(i, init){ try { push(typeof i === 'string' ? i : (i && i.url)); } catch(e){} return _fetch.apply(this, arguments); };
        }
      } catch(e) {}
      try {
        var mo = new MutationObserver(function(){
          var vs = document.querySelectorAll('video, source');
          for (var i = 0; i < vs.length; i++) { push(vs[i].currentSrc || vs[i].src); }
        });
        document.addEventListener('DOMContentLoaded', function(){
          mo.observe(document.documentElement, { childList: true, subtree: true, attributes: true, attributeFilter: ['src'] });
        });
      } catch(e) {}
      // 记录地址后立刻暂停页面里的视频，避免 WKWebView 解码高码率/4K 视频把内存撑爆
      try {
        var paused = new WeakSet();
        setInterval(function(){
          try {
            var vs = document.querySelectorAll('video');
            for (var i = 0; i < vs.length; i++) {
              var v = vs[i];
              push(v.currentSrc || v.src);
              var sources = v.querySelectorAll('source');
              for (var j = 0; j < sources.length; j++) { push(sources[j].src); }
              if (!v.paused) { try { v.pause(); } catch(e) {} }
              if (!paused.has(v)) {
                paused.add(v);
                try { v.preload = 'none'; } catch(e) {}
              }
            }
          } catch(e) {}
        }, 500);
      } catch(e) {}
    })();
    """#

    private static let pollJS = #"""
    (function(){
      try {
        var a = (window.__tbx || []).slice();
        var vs = document.querySelectorAll('video, source');
        for (var i = 0; i < vs.length; i++) {
          var s = vs[i].currentSrc || vs[i].src;
          if (s && /m3u8|\.mp4|\.flv/i.test(s) && a.indexOf(s) < 0) a.push(s);
        }
        return a.join('\n');
      } catch(e) { return ''; }
    })()
    """#

    final class Coordinator: NSObject, WKNavigationDelegate {
        let parent: SniffWebView
        weak var webView: WKWebView?
        private var timer: Timer?
        private var finished = false
        private var ticks = 0

        init(_ parent: SniffWebView) {
            self.parent = parent
        }

        func startTimer() {
            timer?.invalidate()
            let created = Timer(timeInterval: 0.6, repeats: true) { [weak self] _ in
                self?.poll()
            }
            RunLoop.main.add(created, forMode: .common)
            timer = created
        }

        func stopTimer() {
            timer?.invalidate()
            timer = nil
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            if !finished { parent.onStatus("页面已加载，正在嗅探媒体地址…") }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            if !finished { parent.onStatus("页面加载失败：\(error.localizedDescription)") }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            if !finished { parent.onStatus("页面加载失败：\(error.localizedDescription)") }
        }

        private func poll() {
            guard !finished, let webView = webView else { return }
            ticks += 1
            if ticks == 25, !finished {
                parent.onStatus("暂未捕获到媒体地址，可稍候或在页面内点按播放…")
            }
            webView.evaluateJavaScript(SniffWebView.pollJS) { [weak self] result, _ in
                guard let self = self, !self.finished else { return }
                guard let text = result as? String, !text.isEmpty else { return }
                let lines = text.components(separatedBy: "\n").filter { !$0.isEmpty }
                guard let first = lines.first else { return }
                self.finished = true
                self.stopTimer()
                self.parent.onFound(first)
            }
        }
    }
}
