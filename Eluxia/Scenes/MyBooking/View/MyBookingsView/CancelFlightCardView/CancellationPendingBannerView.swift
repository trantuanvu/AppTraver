


import SwiftUI

struct CancellationPendingBannerView: View {
    var body: some View {
        HStack {
            Spacer(minLength: 0)

            Text("Cancellation request pending admin approval")
                .font(.system(size: 14, weight: .semibold))        // 14 semibold
                .foregroundColor(Color(hex: "#F59E0B"))            // text #F59E0B
                .lineLimit(1)                                      // chỉ 1 dòng
                .minimumScaleFactor(0.8)                           // tự co nhỏ nếu thiếu chỗ
                .allowsTightening(true)                            // chữ sát nhau hơn chút

            Spacer(minLength: 0)
        }
        .frame(height: 50)                                         // 🔥 chiều cao 50
        .padding(.horizontal, 16)
        .background(Color(hex: "#FFFBEB"))                         // bg #FFFBEB
        .clipShape(Capsule())                                      // bo tròn 2 đầu
//        .shadow(color: Color(hex: "#F97316").opacity(0.18),
//                radius: 10, x: 0, y: 4)
    }
}
