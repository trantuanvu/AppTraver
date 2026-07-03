

import SwiftUI

// MARK: - Types

enum ToastType {
    case success
    case error
    case warning
    case info

    var themeColor: Color {
        switch self {
        case .success: return Color.green
        case .error:   return Color.red
        case .warning: return Color.orange
        case .info:    return Color.blue
        }
    }

    /// Tên asset icon cho từng loại (bạn tùy chỉnh theo Assets)
    var icon: String {
        switch self {
        case .success: return "success"
        case .error:   return "error_toast"        // ✅ asset "error"
        case .warning: return "warning"
        case .info:    return "info"
        }
    }
}

/// Vị trí hiển thị toast
enum ToastPosition {
    case top
    case bottom
}

// MARK: - Model

struct ToastMessage {
    let id = UUID()
    let type: ToastType
    let title: String
    let message: String
    let duration: Double
    let isError: Bool

    let showCloseButton: Bool
    let closeImageName: String?        // mặc định dùng "cancel_Toast"
    let onClose: (() -> Void)?
}

// MARK: - Manager

final class ToastManager: ObservableObject {
    @Published var currentToast: ToastMessage?
    @Published var showToast: Bool = false

    /// Hàm đơn giản – dùng như cũ
    func show(type: ToastType,
              title: String,
              message: String,
              duration: Double = 8.0,    // ⏰ lâu hơn
              isError: Bool = true) {
        show(
            type: type,
            title: title,
            message: message,
            duration: duration,
            isError: isError,
            showCloseButton: true,
            closeImageName: "cancel_Toast",
            onClose: nil
        )
    }

    /// Hàm full nếu sau này muốn custom thêm
    func show(type: ToastType,
              title: String,
              message: String,
              duration: Double = 8.0,
              isError: Bool = true,
              showCloseButton: Bool,
              closeImageName: String? = nil,
              onClose: (() -> Void)? = nil) {
        let toast = ToastMessage(
            type: type,
            title: title,
            message: message,
            duration: duration,
            isError: isError,
            showCloseButton: showCloseButton,
            closeImageName: closeImageName,
            onClose: onClose
        )

        withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
            currentToast = toast
            showToast = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            self?.hide()
        }
    }

    func hide() {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
            showToast = false
        }
    }
}

// MARK: - View

//struct ToastView: View {
//    let toast: ToastMessage
//    let onDismiss: () -> Void
//
//    var body: some View {
//        ZStack(alignment: .topTrailing) {
//            // Nội dung chính (icon + text)
//            HStack(alignment: .center, spacing: 12) {
//                // 👈 Icon bên trái: dùng asset theo ToastType
//                Image(toast.type.icon)
//                    .resizable()
//                    .scaledToFit()
//                    .frame(width: 16, height: 16)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    Text(toast.title)
//                        .font(.headline)
//                        .foregroundColor(Color(hex: "#DC2626"))
//
//                    Text(toast.message)
//                        .font(.system(size: 16, weight: .medium))
//                        .foregroundColor(Color(hex: "#DC2626"))
//                       // .lineLimit(2)
//                        .fixedSize(horizontal: false, vertical: true)
//                }
//
//                Spacer(minLength: 8)
//            }
//            .padding(.horizontal, 16)
//            .padding(.vertical, 12)
//
//            // 👉 Nút cancel góc trên bên phải
//            if toast.showCloseButton {
//                Button {
//                    toast.onClose?()
//                    onDismiss()
//                } label: {
//                    Image(toast.closeImageName ?? "cancel_Toast")
//                        .renderingMode(.template)
//                        .resizable()
//                        .scaledToFit()
//                        .frame(width: 20, height: 20)
//                        .foregroundColor(Color(hex: "#DC2626"))
//                }
//                .buttonStyle(.plain)
//                .padding(.top, 8)
//                .padding(.trailing, 8)
//            }
//        }
//        .background(
//            RoundedRectangle(cornerRadius: 12)
//                .fill(Color.white)
//                .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
//                .overlay(
//                    RoundedRectangle(cornerRadius: 12)
//                        .stroke(Color(hex: "#DC2626"), lineWidth: 1.5) // 🔴 border luôn #DC2626
//                )
//        )
//    }
//}

//struct ToastView: View {
//    let toast: ToastMessage
//    let onDismiss: () -> Void
//
//    var body: some View {
//        ZStack(alignment: .topTrailing) {
//
//            HStack(alignment: .center, spacing: 12) {
//
//                // Icon trái
//                Image(toast.type.icon)
//                    .resizable()
//                    .scaledToFit()
//                    .frame(width: 18, height: 18)
//
//                VStack(alignment: .leading, spacing: 4) {
//
////                    Text(toast.title)
////                        .font(.system(size: 14, weight: .semibold))
////                        .foregroundColor(Color(hex: "#0E2633"))
//
//                    Text(toast.message)
//                        .font(.system(size: 16, weight: .medium))
//                        .foregroundColor(Color(hex: "#0E2633"))
//                        .fixedSize(horizontal: false, vertical: true)
//                }
//
//                Spacer(minLength: 8)
//            }
//            .padding(.horizontal, 16)
//            .padding(.vertical, 14)
//
//            // Close button
////            if toast.showCloseButton {
////                Button {
////                    toast.onClose?()
////                    onDismiss()
////                } label: {
////                    Image(toast.closeImageName ?? "cancel_Toast")
////                        .resizable()
////                        .scaledToFit()
////                        .frame(width: 18, height: 18)
////                        .foregroundColor(Color(hex: "#6B7280")) // xám nhẹ
////                }
////                .buttonStyle(.plain)
////                .padding(.top, 10)
////                .padding(.trailing, 10)
////            }
//        }
//        .background(
//            RoundedRectangle(cornerRadius: 14)
//                .fill(Color.white)
//                .overlay(
//                    RoundedRectangle(cornerRadius: 14)
//                        .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
//                )
//                .shadow(
//                    color: Color.black.opacity(0.12), // 👈 nhẹ hơn
//                    radius: 12,
//                    x: 0,
//                    y: 4
//                )
//        )
//    }
//}




struct ToastView: View {
    let toast: ToastMessage
    let onDismiss: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {

            // Icon trái
            Image(toast.type.icon)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)

            // Content
            VStack(alignment: .leading, spacing: 4) {

//                if let title = toast.title {
//                    Text(title)
//                        .font(.system(size: 14, weight: .semibold))
//                        .foregroundColor(Color(hex: "#0E2633"))
//                }

                Text(toast.message)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color(hex: "#0E2633"))
                    .fixedSize(horizontal: false, vertical: true)
            }

          //  Spacer(minLength: 8)

            // Close button (optional)
//            if toast.showCloseButton {
//                Button {
//                    toast.onClose?()
//                    onDismiss()
//                } label: {
//                    Image(toast.closeImageName ?? "cancel_Toast")
//                        .resizable()
//                        .scaledToFit()
//                        .frame(width: 16, height: 16)
//                        .foregroundColor(Color(hex: "#6B7280"))
//                }
//                .buttonStyle(.plain)
//            }
            
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)

        // Background + Shadow
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white)

                // Border nhẹ
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
            }
        )
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 2)
        .shadow(color: Color.black.opacity(0.05), radius: 20, x: 0, y: 6)
        .padding(.horizontal, 16)
    }
}


// MARK: - Modifier

struct ToastModifier: ViewModifier {
    @ObservedObject var toastManager: ToastManager
    let position: ToastPosition

    func body(content: Content) -> some View {
        ZStack(alignment: alignment(for: position)) {
            content

            if toastManager.showToast, let toast = toastManager.currentToast {
                ToastView(
                    toast: toast,
                    onDismiss: { toastManager.hide() }
                )
                .padding(paddingInsets(for: position))
                .transition(transition(for: position))
                .animation(
                    .spring(response: 0.25, dampingFraction: 0.9),
                    value: toastManager.showToast
                )
                .zIndex(9999)
            }
        }
    }

    private func alignment(for pos: ToastPosition) -> Alignment {
        switch pos {
        case .top:    return .top
        case .bottom: return .bottom
        }
    }

    private func transition(for pos: ToastPosition) -> AnyTransition {
        switch pos {
        case .top:
            return .move(edge: .top).combined(with: .opacity)
        case .bottom:
            return .move(edge: .bottom).combined(with: .opacity)
        }
    }

    private func paddingInsets(for pos: ToastPosition) -> EdgeInsets {
        let safeTop = safeTopInset()
        let safeBottom = safeBottomInset()
        switch pos {
        case .top:
            return EdgeInsets(top: safeTop + 4, leading: 16, bottom: 0, trailing: 16)
        case .bottom:
            return EdgeInsets(top: 0, leading: 16, bottom: max(12, safeBottom + 12), trailing: 16)
        }
    }
    
    

    private func safeTopInset() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.top ?? 0
    }

    private func safeBottomInset() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.bottom ?? 0
    }
}

// MARK: - View extension

extension View {
    func toast(manager: ToastManager,
               position: ToastPosition = .bottom) -> some View {
        modifier(ToastModifier(toastManager: manager, position: position))
    }
}
