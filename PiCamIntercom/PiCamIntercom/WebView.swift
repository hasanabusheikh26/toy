import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    let url: URL
    
    func makeCoordinator() -> Coordinator {
        Coordinator(url: url)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        
        // Enable JavaScript
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        
        // Enable inline media playback (important for iOS)
        configuration.allowsInlineMediaPlayback = true
        
        // Allow autoplay without user interaction
        configuration.mediaTypesRequiringUserActionForPlayback = []
        
        // Enable picture-in-picture
        configuration.allowsPictureInPictureMediaPlayback = true
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.uiDelegate = context.coordinator
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = false
        webView.scrollView.bounces = false
        webView.isOpaque = false
        webView.backgroundColor = .clear
        
        // Ensure touch events work
        webView.isUserInteractionEnabled = true
        webView.scrollView.isScrollEnabled = true
        
        // Load the URL
        let request = URLRequest(url: url)
        webView.load(request)
        
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        // Reload if URL changes
        if webView.url != url {
            context.coordinator.url = url
            let request = URLRequest(url: url)
            webView.load(request)
        }
    }
    
    // Coordinator to handle permission requests and auto-start
    class Coordinator: NSObject, WKUIDelegate, WKNavigationDelegate {
        var url: URL
        
        init(url: URL) {
            self.url = url
        }
        
        func webView(
            _ webView: WKWebView,
            requestMediaCapturePermissionFor origin: WKSecurityOrigin,
            initiatedByFrame frame: WKFrameInfo,
            type: WKMediaCaptureType,
            decisionHandler: @escaping (WKPermissionDecision) -> Void
        ) {
            // Grant permission for camera and microphone
            decisionHandler(.grant)
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            print("📍 WebView loaded: \(url.absoluteString)")
            
            // Auto-play video and hide UI controls for /cam page
            if url.absoluteString.contains("/cam") {
                print("📹 /cam page loaded, auto-playing and hiding controls...")
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    let script = """
                    // AGGRESSIVE: Hide ALL MediaMTX UI controls
                    var style = document.createElement('style');
                    style.textContent = `
                        /* Hide absolutely everything except video */
                        button, input, select, textarea, form,
                        .controls, .control, .player-controls,
                        [class*="control"], [class*="button"], [class*="btn"],
                        [id*="control"], [id*="button"], [id*="btn"],
                        .overlay, [class*="overlay"], [class*="menu"],
                        nav, header, footer, aside,
                        [role="button"], [onclick],
                        /* MediaMTX specific */
                        .jw-controls, .jw-button, .video-js .vjs-control-bar,
                        .plyr__controls, [class*="play"], [class*="pause"],
                        [class*="volume"], [class*="fullscreen"], [class*="settings"] {
                            display: none !important;
                            visibility: hidden !important;
                            opacity: 0 !important;
                            pointer-events: none !important;
                            position: absolute !important;
                            left: -9999px !important;
                        }
                        
                        /* Video element - full screen, no controls */
                        video {
                            width: 100vw !important;
                            height: 100vh !important;
                            max-width: 100% !important;
                            max-height: 100% !important;
                            object-fit: cover !important;
                            position: fixed !important;
                            top: 0 !important;
                            left: 0 !important;
                            right: 0 !important;
                            bottom: 0 !important;
                            z-index: 1 !important;
                            border: none !important;
                            margin: 0 !important;
                            padding: 0 !important;
                        }
                        
                        /* Remove ALL other elements */
                        body > *:not(video):not(style):not(script) {
                            display: none !important;
                        }
                        
                        /* Body and HTML - clean slate */
                        body, html {
                            margin: 0 !important;
                            padding: 0 !important;
                            overflow: hidden !important;
                            background: black !important;
                            width: 100% !important;
                            height: 100% !important;
                        }
                        
                        /* Disable context menu on video */
                        video::-webkit-media-controls {
                            display: none !important;
                        }
                        video::-webkit-media-controls-enclosure {
                            display: none !important;
                        }
                    `;
                    document.head.appendChild(style);
                    
                    // Auto-play and configure video elements
                    document.querySelectorAll('video').forEach(function(video) {
                        video.play();
                        video.controls = false;
                        video.controlsList = 'nodownload nofullscreen noremoteplayback';
                        video.disablePictureInPicture = true;
                        video.setAttribute('playsinline', '');
                        video.setAttribute('autoplay', '');
                        video.setAttribute('muted', 'false');
                        console.log('▶️ Video configured:', video.src);
                    });
                    
                    // Remove any overlay elements after 1 second
                    setTimeout(function() {
                        document.querySelectorAll('div, span, button, input').forEach(function(el) {
                            if (!el.querySelector('video')) {
                                el.style.display = 'none';
                            }
                        });
                    }, 1000);
                    
                    console.log('✅ ALL controls hidden - video only mode active');
                    """
                    webView.evaluateJavaScript(script) { result, error in
                        if let error = error {
                            print("❌ Video setup error: \(error.localizedDescription)")
                        } else {
                            print("✅ Video controls hidden and autoplay executed")
                        }
                    }
                }
            }
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("❌ WebView navigation failed: \(error.localizedDescription)")
        }
        
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("❌ WebView provisional navigation failed: \(error.localizedDescription)")
        }
    }
}

