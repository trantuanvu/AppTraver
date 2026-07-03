

import SwiftUI

struct SearchResultItem: View {
    let airportName: String      // ví dụ: "Tan Son Nhat International Airport"
    let airportCode: String      // ví dụ: "SGN"
    let cityAndCountry: String   // ví dụ: "Ho Chi Minh City, Vietnam"
    let action: () -> Void
    var pressHighlightEnabled: Bool = true

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image("home_plane") // icon bên trái (giữ như UI cũ)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)

                VStack(alignment: .leading, spacing: 8) {
                    // Dòng 1: Airport + Code
                    Text("\(airportName) (\(airportCode))")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#0F1330"))
                        .lineLimit(1)

                    // Dòng 2: City + Country
                    Text(cityAndCountry)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#345091"))
                        .lineLimit(1)
                }

                Spacer()
            }
            .frame(height: 56)                         // vùng bấm cao, dễ tap
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)                  // padding BÊN TRONG button
            .padding(.vertical, 4)
            .contentShape(RoundedRectangle(cornerRadius: 6)) // 👉 bấm cả cell
        }
        .buttonStyle(HighlightButtonStyle(enabled: pressHighlightEnabled)) // highlight hồng nhạt khi nhấn
    }
}
