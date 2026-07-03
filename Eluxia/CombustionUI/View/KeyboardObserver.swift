


import SwiftUI
import Combine

final class KeyboardObserver: ObservableObject {
    @Published var height: CGFloat = 0
    private var cancellables = Set<AnyCancellable>()

    init() {
        let willChange = NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)
        let willHide   = NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)

        willChange
            .merge(with: willHide)
            .sink { [weak self] notif in
                guard let self else { return }
                withAnimation(.easeOut(duration: 0.25)) {
                    self.height = Self.keyboardHeight(from: notif)
                }
            }
            .store(in: &cancellables)
    }

    private static func keyboardHeight(from notif: Notification) -> CGFloat {
        guard
            let info = notif.userInfo,
            let endFrame = (info[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue
        else { return 0 }
        let screen = UIScreen.main.bounds
        let overlap = max(0, screen.maxY - endFrame.origin.y)
        return overlap
    }
}

// ===== Tap-outside không cướp tap của TextField =====
private struct KeyboardDismisser: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let v = UIView(frame: .zero)
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap))
        tap.cancelsTouchesInView = false          // ❗️Rất quan trọng: không chặn tap của TextField
        v.addGestureRecognizer(tap)
        return v
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject {
        @objc func handleTap() {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

extension View {
    /// Đặt “tap nền để ẩn bàn phím” mà không cướp focus của TextField
    func keyboardDismissOnTapBackground() -> some View {
        background(KeyboardDismisser())
    }

    /// (tuỳ chọn) Gọi khi muốn ẩn bàn phím thủ công
    func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
