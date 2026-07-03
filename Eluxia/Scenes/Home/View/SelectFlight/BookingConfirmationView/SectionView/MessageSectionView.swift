//
//
//
//
//import SwiftUI
//
enum BookingStatus1: String {
    case DRAFT, BOOKED, PROCESSING, EDITED, CONFIRMED, CANCELLED, COMPLETED
}


import SwiftUI

struct MessageSectionView: View {
    let status: String

    private var bookingStatus: BookingStatus1 {
        BookingStatus1(rawValue: status) ?? .PROCESSING
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 10) {

                BookingStatusIconView(status: bookingStatus.rawValue)
                    .frame(width: 20, height: 20)

                Text(messageText(for: bookingStatus))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(borderColor(for: bookingStatus))
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(4)                       // 🟢 chữ dễ đọc hơn

                Spacer()
            }
            .padding(.horizontal, 16)                     // 🟢 tăng padding ngang
            .padding(.vertical, 14)                       // 🟢 tăng padding dọc
        }
        .frame(maxWidth: .infinity, alignment: .leading)  // card full chiều ngang cột
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(borderColor(for: bookingStatus).opacity(0.06))          // 🟢 nền nhạt theo màu trạng thái
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderColor(for: bookingStatus), lineWidth: 1.5)
                )
        )
        .padding(.horizontal, 4)                          // khoảng cách nhẹ với 2 bên cột
        .padding(.top, 4)
        .padding(.bottom, 4)
    }

    private func messageText(for status: BookingStatus1) -> String {
        switch status {
        case .CONFIRMED:
            return """
            Your booking is Successful. Please pay attention to the information of your flight and arrive at the airport at least 2 hours before departure time. We wish you a great trip! Thank you!
            """
        case .PROCESSING, .BOOKED, .EDITED:
            return """
            Your booking is Processing. If you have completed the booking payment, please wait a few minutes, we will check the information and update the booking status.
            """
        case .CANCELLED:
            return "Your booking has been cancelled. If this is not expected, please contact our support team."
        case .COMPLETED:
            return "Your trip has been completed. Thank you for choosing Eluxia!"
        case .DRAFT:
            return "Your booking is still in draft. Please complete all information and proceed to payment."
        }
    }

    private func borderColor(for status: BookingStatus1) -> Color {
        switch status {
        case .CONFIRMED:
            return Color(hex: "#16A34A")       // xanh success
        case .PROCESSING, .BOOKED, .EDITED:
            return Color(hex: "#F59E0B")       // vàng processing
        case .CANCELLED:
            return Color.red.opacity(0.8)
        case .COMPLETED:
            return Color(hex: "#15803D")       // xanh đậm hơn
        case .DRAFT:
            return Color.gray.opacity(0.7)
        }
    }
}
