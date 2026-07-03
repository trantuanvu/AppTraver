import SwiftUI
import WebKit

struct AcledaPaymentWebView: UIViewRepresentable {

    let html: String
    @EnvironmentObject var passengerVM: PassengerInfoViewModel


    // MARK: - Coordinator
    func makeCoordinator() -> AcledaWebViewCoordinator {
        let coordinator = AcledaWebViewCoordinator()

        coordinator.onSuccess = { url in
            DispatchQueue.main.async {
                print("✅ PAYMENT SUCCESS CALLBACK")

                passengerVM.showAcledaSheet = false

                NotificationCenter.default.post(
                    name: .didReceivePaymentCallback,
                    object: url
                )

            }
        }

        coordinator.onFail = { url in
            DispatchQueue.main.async {
                print("❌ PAYMENT FAIL CALLBACK")

                passengerVM.showAcledaSheet = false
                Task {
                           await passengerVM.cancelCurrentPayment()
                       }
                passengerVM.showPaymentFailedPopup = false
                

            }
        }

        return coordinator
    }

    // MARK: - WKWebView init
    func makeUIView(context: Context) -> WKWebView {

        let config = WKWebViewConfiguration()
        config.preferences.javaScriptEnabled = true

        let webView = WKWebView(frame: .zero, configuration: config)

        // ✅ FIX: đúng coordinator
        webView.navigationDelegate = context.coordinator

        return webView
    }

    // MARK: - load HTML once
    func updateUIView(_ webView: WKWebView, context: Context) {

        guard !context.coordinator.didLoad else { return }
        context.coordinator.didLoad = true

        print("🔥 LOAD ACLEDA HTML")

        webView.loadHTMLString(
            html,
            baseURL: URL(string: "https://epaymentuat.acledabank.com.kh")
        )
        
        // 🚨 NEW: destroy logic
          if passengerVM.shouldDestroyPaymentWebView {
              webView.stopLoading()
              webView.navigationDelegate = nil
              webView.loadHTMLString("<html></html>", baseURL: nil)
              
          }
        
    }
    
    // MARK: - REAL Coordinator (FIXED)
    final class AcledaWebViewCoordinator: NSObject, WKNavigationDelegate {
        
        var didLoad = false

        var onSuccess: ((URL) -> Void)?
        var onFail: ((URL) -> Void)?
        var paymentPageLoadCount = 0
        var hasSubmittedPayment = false
        var isFinished = false
        var lastURL: String?
      


    
        
        func webView(
            _ webView: WKWebView,
            didReceiveServerRedirectForProvisionalNavigation navigation: WKNavigation!
        ) {
            print(
                "🔥 REDIRECT TO =",
                webView.url?.absoluteString ?? ""
            )
        }
        
        //

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {

            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            if url.absoluteString.contains("paymentPage.jsp") {

                paymentPageLoadCount += 1

              print("🔥 paymentPage.jsp count =", paymentPageLoadCount)
            }
            
             print("================================")
             
             print("URL =", navigationAction.request.url?.absoluteString ?? "")
             print("METHOD =", navigationAction.request.httpMethod ?? "")
             print("TYPE =", navigationAction.navigationType.rawValue)

             print("HEADERS =")
             print(navigationAction.request.allHTTPHeaderFields ?? [:])

             print("================================")
            
            
            let urlString = url.absoluteString.lowercased()

            // STOP AFTER RESULT
            if isFinished {
                decisionHandler(.cancel)
                return
            }

            // BLOCK LOOP

            lastURL = urlString

  
            // callback từ website Eluxia
            if urlString.contains("/payment/"),
               urlString.contains("/callback") {

                let components = URLComponents(url: url, resolvingAgainstBaseURL: false)

                let status = components?
                    .queryItems?
                    .first(where: { $0.name == "status" })?
                    .value?
                    .lowercased()

                print("🔥 PAYMENT CALLBACK STATUS =", status ?? "nil")

                if status == "success" {

                    isFinished = true
                    onSuccess?(url)
                    decisionHandler(.cancel)
                    return
                }

                if status == "cancel" ||
                   status == "fail" ||
                   status == "failed" {

                    isFinished = true
                    onFail?(url)
                    decisionHandler(.cancel)
                    return
                }
            }

         
            // =====================
            if navigationAction.navigationType == .reload ||
               navigationAction.navigationType == .formSubmitted {

                decisionHandler(.allow)
                return
            }
            
            
            // DEFAULT
            decisionHandler(.allow)
            
        }
        
        // thêm test:
        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationResponse: WKNavigationResponse,
            decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void
        ) {

            if let response = navigationResponse.response as? HTTPURLResponse {

                print("🔥 STATUS =", response.statusCode)
                print("🔥 URL =", response.url?.absoluteString ?? "")
            }

            decisionHandler(.allow)
        }
        
        //
    

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            print("🚀 START LOAD")
        }



        func webView(_ webView: WKWebView,
                     didFail navigation: WKNavigation!,
                     withError error: Error) {
            print("❌ FAIL:", error.localizedDescription)
        }

        func webView(_ webView: WKWebView,
                     didFailProvisionalNavigation navigation: WKNavigation!,
                     withError error: Error) {
            print("❌ URL =", webView.url?.absoluteString ?? "nil")
            print("❌ ERROR =", error.localizedDescription)
        }
        
        func webView(
            _ webView: WKWebView,
            didFinish navigation: WKNavigation!
        ) {
            
            
            webView.configuration.websiteDataStore.httpCookieStore.getAllCookies {
                cookies in

                print("===== COOKIES =====")

                cookies.forEach {
                    print($0.name, "=", $0.value)
                }
            }

            print("CURRENT URL =",
                  webView.url?.absoluteString ?? "")
            
            webView.evaluateJavaScript("""
            Array.from(document.getElementsByTagName('meta'))
            .map(m => m.outerHTML)
            .join('\\n')
            """) { result, error in

                print(result ?? "")
            }

            webView.evaluateJavaScript("""
                document.documentElement.outerHTML
            """) { result, error in

                guard let html = result as? String else { return }

                if html.contains("location.reload") {
                    print("🚨 JS RELOAD FOUND")
                }

                if html.contains("history.go") {
                    print("🚨 HISTORY GO FOUND")
                }

                if html.contains("window.location") {
                    print("🚨 WINDOW LOCATION FOUND")
                }

                if html.contains("paymentPage.jsp") {
                    print("🚨 PAGE CONTAINS paymentPage.jsp")
                }

                if html.lowercased().contains("refresh") {
                    print("🚨 META REFRESH FOUND")
                }
                
                webView.evaluateJavaScript("""
                window.location.href
                """) { result, _ in
                    print("🌍 JS URL =", result ?? "")
                }
                
                webView.evaluateJavaScript("""
                document.body.innerText
                """) { result, _ in

                    let text = (result as? String ?? "")

                    print("🌍 PAGE TEXT =")
                    print(text.prefix(1000))
                }
                
                webView.evaluateJavaScript("""
                Array.from(document.forms).map(f => ({
                    action: f.action,
                    method: f.method,
                    html: f.outerHTML
                }))
                """) { result, error in

                    print("🔥 FORMS =")
                    print(result ?? "")
                }

                // test :
//                webView.evaluateJavaScript("""
//                Array.from(document.querySelectorAll('button,a,input'))
//                .map(x => ({
//                 text: x.innerText || x.value,
//                 id: x.id,
//                 cls: x.className,
//                 onclick: x.getAttribute('onclick')
//                }))
//                """) { result, _ in
//
//                    print("🔥 BUTTONS =")
//                    print(result ?? "")
//                }
                
                //
                
            }
        }
    }
}
