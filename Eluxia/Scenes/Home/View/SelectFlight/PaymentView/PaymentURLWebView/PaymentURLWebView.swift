//
//  PaymentURLWebView.swift
//

import SwiftUI
import WebKit

struct PaymentURLWebView: UIViewRepresentable {

    let url: URL

    @EnvironmentObject
    var passengerVM: PassengerInfoViewModel

    func makeCoordinator() -> Coordinator {

        let coordinator = Coordinator()

        coordinator.onSuccess = { url in

            DispatchQueue.main.async {

                self.passengerVM.showPaymentWebView = false

                NotificationCenter.default.post(
                    name: .didReceivePaymentCallback,
                    object: url
                )

            }

        }

        coordinator.onFail = { _ in

            DispatchQueue.main.async {

                self.passengerVM.showPaymentWebView = false

                Task {
                    await self.passengerVM.cancelCurrentPayment()
                }

            }

        }

        return coordinator
    }

    func makeUIView(context: Context) -> WKWebView {

        let config = WKWebViewConfiguration()

        config.preferences.javaScriptEnabled = true

        let webView = WKWebView(
            frame: .zero,
            configuration: config
        )

        webView.navigationDelegate = context.coordinator

        return webView
    }

    func updateUIView(
        _ webView: WKWebView,
        context: Context
    ) {

        if !context.coordinator.didLoad {

            context.coordinator.didLoad = true

            print("🚀 LOAD PAYMENT URL")
            print(url.absoluteString)

            webView.load(
                URLRequest(url: url)
            )
        }

        if passengerVM.shouldDestroyPaymentWebView {

            print("🔥 Destroy Payment WebView")

            webView.stopLoading()

            webView.navigationDelegate = nil

            webView.loadHTMLString("", baseURL: nil)
        }
    }
}

// MARK: - Coordinator

final class Coordinator: NSObject, WKNavigationDelegate {

    var didLoad = false

    var isFinished = false

    var onSuccess: ((URL) -> Void)?

    var onFail: ((URL) -> Void)?

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {

        guard let url = navigationAction.request.url else {

            decisionHandler(.allow)
            return
        }

        let urlString = url.absoluteString.lowercased()

        print("--------------------------------")
        print("URL =", url.absoluteString)
        print("METHOD =", navigationAction.request.httpMethod ?? "")
        print("--------------------------------")

        if isFinished {

            decisionHandler(.cancel)
            return
        }

        //---------------------------------------------------
        // callback
        //---------------------------------------------------

        if urlString.contains("/payment/")
            && urlString.contains("/callback") {

            let status = URLComponents(
                url: url,
                resolvingAgainstBaseURL: false
            )?
                .queryItems?
                .first(where: { $0.name == "status" })?
                .value?
                .lowercased()

            print("🔥 CALLBACK STATUS =", status ?? "nil")

            switch status {

            case "success":

                isFinished = true

                onSuccess?(url)

                decisionHandler(.cancel)

                return

            case "cancel",
                 "fail",
                 "failed":

                isFinished = true

                onFail?(url)

                decisionHandler(.cancel)

                return

            default:
                break
            }
        }

        decisionHandler(.allow)
    }

    func webView(
        _ webView: WKWebView,
        didStartProvisionalNavigation navigation: WKNavigation!
    ) {

        print("🚀 START LOAD")
    }

    func webView(
        _ webView: WKWebView,
        didFinish navigation: WKNavigation!
    ) {

        print("✅ FINISH")

        print(
            "CURRENT URL =",
            webView.url?.absoluteString ?? "nil"
        )
    }

    func webView(
        _ webView: WKWebView,
        didFail navigation: WKNavigation!,
        withError error: Error
    ) {

        print("❌ FAIL =", error.localizedDescription)
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {

        print("❌ FAIL PROVISIONAL =", error.localizedDescription)
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationResponse: WKNavigationResponse,
        decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void
    ) {

        if let response = navigationResponse.response as? HTTPURLResponse {

            print("STATUS =", response.statusCode)
            print("URL =", response.url?.absoluteString ?? "")
        }

        decisionHandler(.allow)
    }
}
