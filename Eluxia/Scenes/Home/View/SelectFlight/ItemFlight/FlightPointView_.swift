


import SwiftUI

struct FlightPointView_: View {
    let date: String
    let time: String
    let city: String
    let code: String
    var context: FlightCardContext = .yourFlight   // ⬅️ giữ nguyên context

    var body: some View {
        VStack(spacing: 5) {

            // FIX: dot giữa đẹp hơn & khoảng cách sát lại
            HStack(spacing: 2) {   // ⚙️ giảm spacing
                Text(time)
                Text("·")          // dùng middle dot
                    .baselineOffset(1) // đẩy nhẹ cho cân với chữ
                Text(date)
                   
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .font(.system(size: 10, weight: .regular))
            .foregroundColor(Color(hex: "#71717A"))

            Text(code)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))

            Text(city)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color(hex: "#71717A"))
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .allowsTightening(true)
                .layoutPriority(1)
        }
        .frame(minWidth: 92, idealWidth: 100, maxWidth: 120)
    }
}
