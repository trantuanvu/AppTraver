


import SwiftUI

struct CancelPassengerRowView: View {
    let passenger: CancelBookingPassengerItem
    var isOn: Bool
    var onToggle: (Bool) -> Void

    // MARK: - Status helpers

    // ✅ Active thì cho tick, còn lại là chip
    private var isActive: Bool {
        passenger.status.caseInsensitiveCompare("Active") == .orderedSame
    }

    // ✅ Trả về text + màu cho chip Cancelled / Pending
    private var statusChipInfo: (text: String, color: Color)? {
        if passenger.status.caseInsensitiveCompare("Cancelled") == .orderedSame {
            return ("Cancelled", Color(hex: "#22C55E"))
        }
        if passenger.status.caseInsensitiveCompare("Pending") == .orderedSame {
            return ("Pending", Color(hex: "#F59E0B"))
        }
        return nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // ===== Hàng 1: tên + loại + status / checkbox =====
            HStack(alignment: .center, spacing: 12) {
                Text("\(passenger.title) \(passenger.fullName)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#1E293B"))

                Spacer()

                Text(passenger.typeText)               // Adult / Child / Infant
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#64748B"))

                if let info = statusChipInfo, !isActive {
                    // 🔹 Cancelled / Pending → chip text
                    Text(info.text)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(info.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(info.color.opacity(0.12))
                        .cornerRadius(999)
                } else {
                    // 🔹 Active → checkbox
                    KCheckbox(isOn: isOn) {
                        onToggle(!isOn)
                    }
                }
            }

            // ===== Hàng 2: Cancellation fee =====
            HStack(spacing: 4) {
                Text("Cancellation fee:")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(Color(hex: "#1E293B"))

                Text(passenger.cancelFeeText)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#EF4444"))

                Spacer()
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
        .cornerRadius(12)
    }
}


