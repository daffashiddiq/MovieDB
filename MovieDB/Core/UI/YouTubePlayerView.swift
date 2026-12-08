//
//  YouTubePlayerView.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import SwiftUI
import WebKit

struct YouTubePlayerView: UIViewRepresentable {
    let videoKey: String
    let onReady: () -> Void
    let onError: (Int) -> Void

    private static let origin = "https://\(Bundle.main.bundleIdentifier ?? "app.local")"

    func makeCoordinator() -> Coordinator {
        Coordinator(onReady: onReady, onError: onError)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.userContentController.add(context.coordinator, name: "player")

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        load(into: webView, context: context)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.loadedKey != videoKey else { return }
        load(into: webView, context: context)
    }

    static func dismantleUIView(_ webView: WKWebView, coordinator: Coordinator) {
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "player")
    }

    private func load(into webView: WKWebView, context: Context) {
        guard videoKey.range(of: "^[A-Za-z0-9_-]+$", options: .regularExpression) != nil else {
            onError(2)
            return
        }
        context.coordinator.loadedKey = videoKey
        webView.loadHTMLString(Self.html(videoKey: videoKey), baseURL: URL(string: Self.origin))
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, WKScriptMessageHandler {
        var loadedKey: String?
        private let onReady: () -> Void
        private let onError: (Int) -> Void

        init(onReady: @escaping () -> Void, onError: @escaping (Int) -> Void) {
            self.onReady = onReady
            self.onError = onError
        }

        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any],
                  let event = body["event"] as? String else { return }
            switch event {
            case "ready": onReady()
            case "error": onError(body["code"] as? Int ?? 0)
            default: break
            }
        }
    }

    // MARK: - HTML

    private static func html(videoKey: String) -> String {
        """
        <!DOCTYPE html>
        <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
          <style>
            html, body { margin: 0; height: 100%; background: #000; }
            #player { position: absolute; inset: 0; width: 100%; height: 100%; }
          </style>
        </head>
        <body>
          <div id="player"></div>
          <script>
            function post(message) { window.webkit.messageHandlers.player.postMessage(message); }
            function onYouTubeIframeAPIReady() {
              new YT.Player('player', {
                videoId: '\(videoKey)',
                playerVars: { autoplay: 1, mute: 1, playsinline: 1, rel: 0, origin: '\(origin)' },
                events: {
                  onReady: function (e) { e.target.mute(); e.target.playVideo(); post({ event: 'ready' }); },
                  onError: function (e) { post({ event: 'error', code: e.data }); }
                }
              });
            }
          </script>
          <script src="https://www.youtube.com/iframe_api"
                  onerror="post({ event: 'error', code: -1 })"></script>
        </body>
        </html>
        """
    }
}
