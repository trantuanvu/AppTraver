

import SwiftUI

/// Nền vé 3D với notch lõm + shadow gradient nổi
struct TicketBackground3D_1: View {
    let dividerRatio: CGFloat
    var dividerColor: Color = Color.gray.opacity(0.6) // default
    
    var body: some View {
        ZStack {
            // Base shape
            let ticketShape = TicketShape3D(dividerRatio: dividerRatio)
            
            // 1️⃣ Fill gradient + drop shadow để card nổi lên
            ticketShape
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white,                      // trên sáng hơn
                            Color(hex: "#F7F8FC")             // dưới hơi xám nhẹ
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color(hex: "#f2f2f2").opacity(0.10),
                        radius: 12,
                        x: 0,
                        y: 6)   // bóng mềm, kéo xuống dưới
        
            // 2️⃣ Viền nhẹ để tách khỏi background
            ticketShape
                .stroke(
                    Color(hex: "#E2E4F0"),
                    lineWidth: 0.8
                )

            // 3️⃣ Shadow gradient quanh notch + dashed divider như cũ
            GeometryReader { geo in
                let dividerY = geo.size.height * dividerRatio
                let notchRadius: CGFloat = 12

                // 2 bên notch
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [Color.clear]),
                            center: .center,
                            startRadius: 0,
                            endRadius: notchRadius * 2
                        )
                    )
                    .frame(width: notchRadius * 2, height: notchRadius * 2)
                    .position(x: 0, y: dividerY)

                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [Color.clear]),
                            center: .center,
                            startRadius: 0,
                            endRadius: notchRadius * 2
                        )
                    )
                    .frame(width: notchRadius * 2, height: notchRadius * 2)
                    .position(x: geo.size.width, y: dividerY)

                // Dashed divider line
                DashedDivider()
                    .stroke(style: StrokeStyle(lineWidth: 1.2, dash: [6]))
                    .foregroundColor(dividerColor)
                    .frame(height: 1)
                    .position(x: geo.size.width / 2, y: dividerY)
            }
        }
    }
}


// MARK: - MyBookingCardView

struct MyBookingCardView: View {
    let booking: MyBookingCardItem
    var onViewDetails: ((String) -> Void)?
   // var onContinuePayment: (() -> Void)?
    var onContinuePayment: ((String) -> Void)?
    @State private var cutYs: [CGFloat] = []
    var onCancelBooking: ((String) -> Void)?
    
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
 
    private var paymentStatusColor: Color {
        Color(hex: booking.paymentStatusColorHex)
    }

    private var bookingStatusColor: Color {
        Color(hex: booking.bookingStatusColorHex)
    }
    
    /// Có đang show banner "Cancellation request pending..." không
    private var showPendingBanner: Bool {
        booking.showPendingCancelBanner || booking.bookingStatusText == "Cancelling"
    }
    /// Ratio cho dashed divider tùy theo layout cao / thấp
    /// (có banner + nhiều flight thì card cao hơn -> giảm ratio để dashed nằm gần header như design)
    private var dividerRatioForCurrentLayout: CGFloat {
        if showPendingBanner {
            return 0.24   // thấp hơn để dashed không bị tụt xuống
        } else {
            return 0.30   // default khi không có banner
        }
    }
    
    var body: some View {
   
        VStack(spacing: 0) {
            headerSection
                .padding(.vertical, 16)
                .reportY()

            VStack(spacing: 16) {
                ForEach(Array(booking.flights.enumerated()), id: \.element.id) { index, flight in
                    FlightRowView(flight: flight)

                    if index < booking.flights.count - 1 {
                        Color.clear.frame(height: 0).reportY()
                    }
                }
            }
            .padding(.vertical, 16)

            Color.clear.frame(height: 0).reportY()

            buttonsSection
                .padding(.vertical, 16)
        }
        .padding(.horizontal, 24)
        .background(
            TicketBackgroundMultiCut(cutYs: cutYs)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
        .coordinateSpace(name: "TicketSpace")
        .onPreferenceChange(TicketSectionYKey.self) { values in
            cutYs = values.map { max(0, $0 - 16 + 20) }
        }
        .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
        
    }

    // MARK: - Header Section
    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 2) {
                    Text(booking.orderIdText)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#1E293B"))

                    Text(booking.orderCode)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "#1E293B"))
                        .lineLimit(1)
                }

                HStack(spacing: 2) {
                    Text(booking.bookedDateLabel)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#1E293B"))

                    Text(booking.bookedDateText)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "#1E293B"))
                }
                .padding(.top, 10)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(booking.paymentStatusText)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(paymentStatusColor)

                Text(booking.totalAmountText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#345091"))
                    .padding(.top, 10)
            }
        }
    }

    
    // MARK: - Buttons + Banner Section
    private var buttonsSection: some View {
        VStack(spacing: 12) {

            // 🔥 Banner pending cancel nằm ngay trên buttons – giống design
            if showPendingBanner {
                CancellationPendingBannerView()
            }

            if booking.showContinuePaymentButton {
                // ✅ Case 1: UNPAID → ưu tiên Continue to payment
                VStack(spacing: 8) {
                    Button(action: {
                        onContinuePayment?(booking.id)
                    }) {
                        Text("Continue to payment")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(Color(hex: "#F59E0B"))
                            .cornerRadius(12)
                    }

                    // Nếu muốn có thêm View details cho unpaid thì giữ
                    if booking.showViewDetailsButton {
                        viewDetailsButton
                    }
                }

            } else if booking.showCancelBookingButton {
                // ✅ Case 2: Có quyền hủy → 2 nút ngang
                HStack(spacing: 12) {
                    viewDetailsButton
                    cancelBookingButton
                }

            } else if booking.showViewDetailsButton {
                // ✅ Case 3: chỉ được xem chi tiết
                viewDetailsButton
            }
        }
    }

    private var viewDetailsButton: some View {
        Button(action: { onViewDetails?(booking.id) }) {
            Text("View details")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "#3A6BB2"))
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                        .background(Color.white.cornerRadius(12))
                )

        }
    }
    
    private var cancelBookingButton: some View {
        Button(action: { onCancelBooking?(booking.id) }) {
            Text("Cancel booking")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(Color(hex: "#F04444"))
                .cornerRadius(12)
        }
    }
}
