

import SwiftUI

struct TicketTypeItemView: View {
    let model: TicketTypeModel
    var isSelected: Bool = false

    var body: some View {
        ZStack {
            
            // ===== BACKGROUND =====
            Group {
                if isSelected {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#3C7FC5"),
                            Color(hex: "#374B90")
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                } else {
                    Color.white
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            
            // ===== INNER TOP HIGHLIGHT (giả ánh sáng) =====
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(isSelected ? 0.25 : 0.6),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .center
                    ),
                    lineWidth: 1
                )
                .blendMode(.overlay)

            // ===== CONTENT =====
            VStack(alignment: .leading, spacing: 10) {
                
                HStack {
                    Text(model.cabinName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(isSelected ? .white : Color(hex: "#71717A"))

                    Spacer()

                    Text(PriceUtils.formatPricePerPax(currencyCode: model.currency, amount: model.pricePerPax))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(isSelected ? .white : Color(hex: "#0F1330"))
                }

                Rectangle()
                    .fill(Color(hex: "#D1D5DB").opacity(isSelected ? 0.3 : 1))
                    .frame(height: 1)

                VStack(alignment: .leading, spacing: 8) {
                    
                    row(icon: isSelected ? "backpack_tk_at" : "backpack_tk",
                        title: "Cabin baggage: ",
                        value: model.cabinBaggage)

                    row(icon: isSelected ? "luggage_at" : "ticket_luggage",
                        title: "Checked baggage: ",
                        value: model.checkedBaggage)

                    simpleRow(icon: isSelected ? "calendar-clock_at" : "calendar-clock",
                              text: model.reschedulable ? "Reschedulable" : "Non-reschedulable")

                    simpleRow(icon: isSelected ? "wallet_at" : "wallet",
                              text: model.refundable ? "Refundable" : "Non refundable")
                }
            }
            .padding(16)
        }
        
        
        // ===== 3D REALISTIC CARD SHADOW =====

        // 1. contact shadow (đáy – quan trọng nhất)
        .shadow(
            color: Color.black.opacity(isSelected ? 0.22 : 0.14),
            radius: isSelected ? 14 : 10,
            x: 0,
            y: isSelected ? 10 : 6
        )

        // 2. main lift shadow (tạo độ nổi)
        .shadow(
            color: Color.black.opacity(isSelected ? 0.16 : 0.10),
            radius: isSelected ? 24 : 16,
            x: 0,
            y: isSelected ? 16 : 10
        )

        // 3. ambient shadow (lan nền)
        .shadow(
            color: Color.black.opacity(0.06),
            radius: 40,
            x: 0,
            y: 20
        )

        // ===== EDGE LIGHT (giữ lại nhưng chỉnh nhẹ) =====
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(isSelected ? 0.45 : 0.6),
                            Color.clear,
                            Color.black.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
                .blendMode(.overlay)
        )

        // ===== REAL 3D LIFT ANIMATION =====
       // .scaleEffect(isSelected ? 1.03 : 1.0)
        .offset(y: isSelected ? -2 : 0)
        .animation(.spring(response: 0.28, dampingFraction: 0.75), value: isSelected)

        // ===== LIFT EFFECT =====
    
        
        .frame(height: 176)
        .frame(maxWidth: .infinity)
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}


// MARK: - Subviews
private extension TicketTypeItemView {
    
    func row(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(icon)
                .resizable()
                .frame(width: 20, height: 20)
            
            (
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                +
                Text(value)
                    .font(.system(size: 12))
            )
            .foregroundColor(isSelected ? .white : Color(hex: "#71717A"))
            
            Spacer()
        }
    }
    
    func simpleRow(icon: String, text: String) -> some View {
        HStack(spacing: 8) {
            Image(icon)
                .resizable()
                .frame(width: 20, height: 20)
            
            Text(text)
                .font(.system(size: 12))
                .foregroundColor(isSelected ? .white : Color(hex: "#71717A"))
            
            Spacer()
        }
    }
}
