

import SafariServices
import SwiftUI



import SafariServices
import SwiftUI

struct SafariView: UIViewControllerRepresentable {
    let url: URL
    let onDismiss: () -> Void
    let onPaymentCompleted: (URL) -> Void
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let vc = SFSafariViewController(url: url)
        vc.delegate = context.coordinator
        vc.preferredBarTintColor = .white
        vc.preferredControlTintColor = .systemBlue
        vc.dismissButtonStyle = .close
        return vc
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onDismiss: onDismiss, onPaymentCompleted: onPaymentCompleted)
    }
    
    class Coordinator: NSObject, SFSafariViewControllerDelegate {
        let onDismiss: () -> Void
        let onPaymentCompleted: (URL) -> Void
        
        init(onDismiss: @escaping () -> Void, onPaymentCompleted: @escaping (URL) -> Void) {
            self.onDismiss = onDismiss
            self.onPaymentCompleted = onPaymentCompleted
        }
        
        func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
            onDismiss()
        }
    }
}
