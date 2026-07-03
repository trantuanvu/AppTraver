

import SwiftUI

struct BookingContactInfoSectionView: View {
    let contactInfo: ContactInfo
    let bookingInfo: BookingInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Title "Booking Information"
            Text("Booking information")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: "#1E293B"))
                .padding(.bottom, 8)

            VStack(alignment: .leading, spacing: 8) {
                lineDot(
                    title: "Order ID:",
                    value: bookingInfo.orderId ?? "")
                HStack(alignment: .top, spacing: 8) {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 6, height: 6)
                        .padding(.top, 6)
                    Text("Booking Status:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#1E293B"))
                    Text("\(bookingInfo.bookingStatus ?? "")")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(bookingInfo.bookingStatus == "CONFIRMED" ? Color(hex: "#22C55E") : Color(hex: "#F59E0B"))

                    BookingStatusLoadingView(status: bookingInfo.bookingStatus)
                              .frame(width: 20, height: 20)
                    
                }
                .padding(.horizontal, 16)
                

            }
       
            Divider()
                .background(Color(hex: "#E5E7EB"))
                .padding(.vertical, 0)

            // Title "Contact Information"
            Text("Contact information")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: "#1E293B"))
                .padding(.bottom, 8)

            VStack(alignment: .leading, spacing: 4) {
                lineDot(
                    title: "Name:",
                    value: contactInfo.name ?? "")
                lineDot(
                    title: "Phone number:",
                    value: contactInfo.phoneNumber ?? "")

                lineDot(
                    title: "Email:",
                    value: contactInfo.email ?? "")

            }
        
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4) // Shadow for the whole section
    }
    
    private func lineDot(title: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            // dấu chấm đen bên trái
            Circle()
                .fill(Color.black)
                .frame(width: 6, height: 6)
                .padding(.top, 6)

            // "Title: VALUE"
            // Tránh if-let sai kiểu (String không Optional) → dùng chuỗi + kiểm tra isEmpty
            Text("\(title) \(value)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#1E293B"))
               // .lineLimit(1)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)

            Spacer()
        }
        .padding(.horizontal, 16)
    }
}
