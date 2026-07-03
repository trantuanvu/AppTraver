//
//  PlainCapsuleButtonStyle.swift
//  Eluxia
//
//  Created by admin on 19/10/25.
//

// AppButtonStyles.swift
import SwiftUI

struct PlainCapsuleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            // Cho phép hit area chuẩn theo bo góc bạn thường dùng
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            // Hiệu ứng nhấn nhẹ, không đổi nền hệ thống
            .opacity(configuration.isPressed ? 0.85 : 1.0)
    }
}
