//
//  DateItemView.swift
//  Eluxia
//
//  Created by admin on 14/9/25.
//

// DateItemView.swift
import SwiftUI

struct DateItemView: View {
    let date: Date
    let isSelected: Bool

    private var backgroundStyle: AnyShapeStyle {
        if isSelected {
            AnyShapeStyle(
                LinearGradient(
                    colors: [
                        Color(hex: "#B4A4CB"),
                        Color(hex: "#7A85B9"),
                        Color(hex: "#345091")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        } else {
            AnyShapeStyle(Color(hex: "#F2F3F8")) // nền sáng hơn
        }
    }

    private var borderColor: Color {
        isSelected ? .clear : Color(hex: "#EBEDF4")
    }

    private var foregroundColor: Color {
        isSelected ? .white : Color(hex: "#345091")
    }

    var body: some View {
        let cal = Calendar.current
        let day = cal.component(.day, from: date)
        let month = cal.component(.month, from: date)
        let weekday = date.formatted(.dateTime.weekday(.abbreviated))
        let dayMonth = String(format: "%02d/%02d", day, month) // dd/MM

        VStack(spacing: 4) {
            Text(weekday)
                .font(.system(size: 8, weight: .regular))
                .foregroundColor(foregroundColor)

            Text(dayMonth)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(foregroundColor)
        }
        .frame(width: 60, height: 56)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(backgroundStyle)
                .shadow(
                    color: isSelected
                        ? Color.black.opacity(0.15) // shadow rõ hơn khi chọn
                        : Color.black.opacity(0.05), // nhẹ khi chưa chọn
                    radius: isSelected ? 5 : 3,
                    x: 0, y: 2
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(borderColor, lineWidth: 1)
        )
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}
