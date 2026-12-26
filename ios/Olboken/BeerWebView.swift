import SwiftUI
import WebKit

/// Where ratings are stored: Documents/olboken.json (visible in the Files app as a backup).
enum Store {
    static var url: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("olboken.json")
    }

    /// Saved JSON, only if it parses as an object.
    static func load() -> String? {
        guard let data = try? Data(contentsOf: url),
              (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] != nil,
              let text = String(data: data, encoding: .utf8) else { return nil }
        return text
    }

    static func save(_ text: String) {
        guard let data = text.data(using: .utf8),
              (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] != nil else { return }
        try? data.write(to: url, options: .atomic)
    }
}

/// Serves the bundled page from olboken://app/ so it has a stable origin.
final class BundleSchemeHandler: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url else { return }
        let name = url.lastPathComponent.isEmpty || url.lastPathComponent == "/" ? "index.html" : url.lastPathComponent
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        guard let fileURL = Bundle.main.url(forResource: base, withExtension: ext),
              let data = try? Data(contentsOf: fileURL) else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        let mime: String
        switch ext {
        case "html": mime = "text/html; charset=utf-8"
        case "js": mime = "text/javascript; charset=utf-8"
        case "css": mime = "text/css; charset=utf-8"
        case "png": mime = "image/png"
        default: mime = "application/octet-stream"
        }
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: ["Content-Type": mime, "Content-Length": "\(data.count)"])!
        task.didReceive(response)
        task.didReceive(data)
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}

struct BeerWebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(BundleSchemeHandler(), forURLScheme: "olboken")
        config.websiteDataStore = .default()

        let saved = Store.load() ?? "null"
        let auth = Keychain.load().flatMap { text -> String? in
            guard let data = text.data(using: .utf8),
                  (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] != nil else { return nil }
            return text
        } ?? "null"
        var server = "null"
        if Config.supabaseURL.hasPrefix("https://"), !Config.supabaseKey.isEmpty,
           let data = try? JSONSerialization.data(withJSONObject: ["url": Config.supabaseURL, "key": Config.supabaseKey]),
           let text = String(data: data, encoding: .utf8) {
            server = text
        }
        let boot = WKUserScript(
            source: "window.OLBOKEN_APP=true;window.OLBOKEN_SAVED=\(saved);window.OLBOKEN_AUTH=\(auth);window.OLBOKEN_SUPABASE=\(server);",
            injectionTime: .atDocumentStart, forMainFrameOnly: true)
        config.userContentController.addUserScript(boot)
        config.userContentController.add(context.coordinator, name: "olboken")
        config.userContentController.add(context.coordinator, name: "olbokenAuth")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = true
        webView.navigationDelegate = context.coordinator
        webView.load(URLRequest(url: URL(string: "olboken://app/index.html")!))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let text = message.body as? String else { return }
            if message.name == "olboken" { Store.save(text) }
            if message.name == "olbokenAuth" { Keychain.save(text) }
        }

        // Links to other websites open in Safari.
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if let url = action.request.url, url.scheme == "http" || url.scheme == "https",
               action.navigationType == .linkActivated {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }
    }
}
