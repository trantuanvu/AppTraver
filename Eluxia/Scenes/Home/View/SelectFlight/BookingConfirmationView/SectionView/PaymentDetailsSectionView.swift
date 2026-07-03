//
//
//
//import SwiftUI
//
//struct PaymentDetailsSectionView: View {
//    let paymentInfo: PaymentInfo
//
//    var body: some View {
//        VStack {
//            VStack(alignment: .leading, spacing: 0) {
//                // HEADER
//                HStack {
//                    Text("Payment Details")
//                        .font(.system(size: 20, weight: .semibold))
//                        .foregroundColor(Color(hex: "#1E293B"))
//
//                    Spacer()
//                }
//                .padding(.horizontal, 16)
//                .frame(height: 68)
//                .background(Color(hex: "#EDF7FD"))
//
//                // CONTENT
//                VStack(alignment: .leading, spacing: 8) {
//                    
//                    HStack(alignment: .top, spacing: 8) {
//                        if (paymentInfo.paymentStatus != nil) {
//
//                            Text("Payment Status:")
//                                .font(.system(size: 14, weight: .medium))
//                                .foregroundColor(Color(hex: "#1E293B"))
//                            
//                            Spacer()
//                            
//                            Text(paymentInfo.paymentStatus!)
//                                .font(.system(size: 14, weight: .medium))
//                                .foregroundColor(
//                                    paymentInfo.paymentStatus == "PAID"
//                                    ? Color(hex: "#16A34A")
//                                    : Color(hex: "#F59E0B"))
//                            
//                        }
//                    }
//                    .padding(.horizontal, 16) 
//                    
//                    if ((paymentInfo.paymentMethod) != nil) {
//                        lineDot(title: "Payment Method: ", value: paymentInfo.paymentMethod!)
//                        
//                    }
//                   
//                }
//                .padding(16)
//                .frame(maxWidth: .infinity, alignment: .leading)
//                .background(Color.white)
//            }
//         
//            .background(Color.white)
//            .clipShape(RoundedRectangle(cornerRadius: 12)) // bo góc 12 cho cả header + content
//            .shadow(radius: 8, x: 0, y: 4) // shadow cho card
//            .padding(.top, 8)
//        }
//       // .padding(.horizontal, 16)
//       // .padding(.top, 8)
//    }
//    
//    
//    private func lineDot(title: String, value: String) -> some View {
//        HStack(alignment: .top, spacing: 8) {
//            // dấu chấm đen bên trái
////            Circle()
////                .fill(Color.black)
////                .frame(width: 6, height: 6)
////                .padding(.top, 6)
//
//            // "Title: VALUE"
//      
//            Text(title)
//            Spacer()
//            Spacer()
//            Text(value)
//                .font(.system(size: 14, weight: .medium))
//                .foregroundColor(Color(hex: "#1E293B"))
//                .lineLimit(1)
//                .multilineTextAlignment(.leading)
//
//            Spacer()
//        }
//        .padding(.horizontal, 16)
//    }
//}
//







import SwiftUI


struct PaymentDetailsSectionView: View {
    let paymentInfo: PaymentInfo

    var body: some View {
        VStack(spacing: 0) {

            // HEADER
            HStack {
                Text("Payment Details")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color(hex: "#1E293B"))
                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 68)
            .frame(maxWidth: .infinity)
            .background(Color(hex: "#EDF7FD"))

            // CONTENT
            VStack(alignment: .leading, spacing: 8) {

                if let status = paymentInfo.paymentStatus {
                    HStack {
                        Text("Payment Status:")
                            .font(.system(size: 14, weight: .medium))
                        Spacer()
                        Text(status)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(
                                status == "PAID"
                                    ? Color(hex: "#16A34A")
                                    : Color(hex: "#F59E0B")
                            )
                            .frame(alignment: .trailing) // ✅ căn phải
                    }
                    .frame(maxWidth: .infinity) // ✅ full width như PassengerInformationItemView
                    .padding(.horizontal, 16)  // padding content
                }

                if let method = paymentInfo.gatewayName {
                    lineDot(title: "Payment Method:", value: method)
                }

            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 4)
       // .padding(.horizontal, 16) // ✅ full width
        .padding(.top, 8)
    }

    private func lineDot(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#1E293B"))

            Spacer() // ✅ đẩy value sang phải

            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#1E293B"))
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing) // ✅ canh giống Payment Status
        }
        .frame(maxWidth: .infinity) // ✅ full width HStack
        .padding(.horizontal, 16)   // padding bằng Payment Status HStack
    }
}
