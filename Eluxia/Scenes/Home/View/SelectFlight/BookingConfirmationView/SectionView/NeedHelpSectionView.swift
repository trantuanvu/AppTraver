//
//
//import SwiftUI
//
//struct NeedHelpSectionView: View {
//    /// Order ID thật lấy từ API
//    let orderId: String
//
//    /// Text hiển thị OrderID – nếu rỗng thì fallback cho đẹp
//    private var orderIdDisplay: String {
//        orderId.isEmpty ? "your Order ID" : orderId
//    }
//
//    var body: some View {
//        VStack(spacing: 0) {
//            // HEADER
//            HStack {
//                Text("Need Help?")
//                    .font(.system(size: 20, weight: .semibold))
//                    .foregroundColor(Color(hex: "#1E293B"))
//
//                Spacer()
//            }
//            .padding(.horizontal, 16)
//            .frame(height: 68)
//            .background(Color(hex: "#EDF7FD"))
//
//            // CONTENT
//            HStack(alignment: .top, spacing: 12) {
//                Image("needhelp")
//                    .resizable()
//                    .frame(width: 80, height: 80)
//
//                VStack(alignment: .leading, spacing: 6) {
//                    Text(verbatim: "If you need any assistance regarding this booking, please send us a message with the Order ID: \(orderIdDisplay) to support@kfly.com.")
//                    
//                    Text(verbatim: "We will respond to you within 48 hours.")
//                }
//                .font(.system(size: 12, weight: .medium))
//                .foregroundColor(Color(hex: "#0F1330"))
//                .multilineTextAlignment(.leading)
//                .fixedSize(horizontal: false, vertical: true)   // đảm bảo không bị cắt chữ
//
//                Spacer(minLength: 0)
//            }
//            .padding(16)
//            .frame(maxWidth: .infinity, alignment: .leading)
//            .background(Color.white)
//        }
//        .background(Color.white)
//        .clipShape(RoundedRectangle(cornerRadius: 12))
//        .shadow(radius: 8, x: 0, y: 4)
//        .padding(.top, 8)
//    }
//}




import SwiftUI

struct NeedHelpSectionView: View {

    let orderId: String
    
    private var orderIdDisplay: String {
        orderId.isEmpty ? "your Order ID" : orderId
    }
    
    private let supportEmail = "support@kfly.com"

    var body: some View {
        VStack(spacing: 0) {
            
            // HEADER
            HStack {
                Text("Need help?")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(hex: "#1E293B"))
                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 60)
            .background(Color(hex: "#EEF1F6"))

            // CONTENT
            HStack(alignment: .top, spacing: 14) {
                
                Image("needhelp")
                    .resizable()
                    .frame(width: 72, height: 72)
                
                VStack(alignment: .leading, spacing: 6) {
                    
                    // TEXT WITH CLICKABLE EMAIL
                    Text("If you need any assistance regarding this booking, please send us a message with the Order ID: \(orderIdDisplay) to ")
                    
                    + Text(supportEmail)
                        .underline()
                        .foregroundColor(Color(hex: "#2563EB"))
                    
                    + Text(".")
                    
                    Text("We will respond to you within 48 hours.")
                        .padding(.top, 4)
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color(hex: "#0F1330"))
                .multilineTextAlignment(.leading)
                .onTapGesture {
                    openMail()
                }

                Spacer(minLength: 0)
            }
            .padding(16)
            .background(Color.white)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        .padding(.top, 8)
    }
}



extension NeedHelpSectionView {
    
    private func openMail() {
        let subject = "Booking Support - \(orderIdDisplay)"
        let body = """
        Hello Support Team,

        I need assistance regarding my booking.

        Order ID: \(orderIdDisplay)

        Thank you.
        """
        
        let urlString = "mailto:\(supportEmail)?subject=\(subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&body=\(body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
}
