
//
//  BottomSummaryView.swift
//  Eluxia
//

import SwiftUI

struct BottomSummaryView: View {
    @EnvironmentObject var bookingRouter: BookingRouter

    let selectedModel: TicketTypeModel
    var paxCount: Int = 1
    var onContinue: (() -> Void)? = nil
    var totalOverride: Double? = nil    // 👈 thêm


    private var perPaxFullString: String {
        PriceUtils.formatPrice(currencyCode: selectedModel.currency,
                               amount: selectedModel.pricePerPax)
    }
    
    // /pax hiển thị từ avgPrice + currency
    private var perPaxFormatted: String {
        let perPax: Double

        if let _ = totalOverride {
            // totalOverride = total thật → chia pax
            perPax = totalAmount / Double(paxUsed)
        } else {
            // fallback API
            perPax = selectedModel.pricePerPax
            
        }

        return PriceUtils.formatPrice(
            currencyCode: selectedModel.currency,
            amount: perPax
        )
    }

    // Số pax dùng từ API trước
    private var paxUsed: Int {
        // 1️⃣ ƯU TIÊN USER CHỌN
        if paxCount > 0 {
               return paxCount
           }

        // 2️⃣ fallback API (nếu có)
        if let apiPax = selectedModel.totalPax, apiPax > 0 {
            return apiPax
        }

        // 3️⃣ cuối cùng
        return 1
    }


    private var perPaxSymbol: String { perPaxFullString.first.map { String($0) } ?? "" }

    private var perPaxAmountString: String {
        var s = perPaxFullString
        if !s.isEmpty { s.removeFirst() }
        return s
    }

    private var totalAmount: Double {
           if let ov = totalOverride { return ov }
           if let apiTotal = selectedModel.totalPrice { return apiTotal }
           return selectedModel.pricePerPax * Double(paxUsed)
       }
    
    
       private var totalFormatted: String {
           PriceUtils.formatTotalForPaxes(
               currencyCode: selectedModel.currency,
               amount: totalAmount,
               paxCount: paxUsed
           )
       }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {

                    Text(perPaxFormatted) // /pax = avgPrice
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "#345091"))
                    Text("/pax")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#345091"))
                }
                Text(totalFormatted) // total = totalPrice (nếu có)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#0F1330"))
            }

            Spacer()

            Button(action: {
                if let action = onContinue { action() }
                else { bookingRouter.path.append(.passengerInfo) }
            }) {
                Text("Continue")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 103, height: 48)
                    .background(Color(hex: "#F59E0B"))
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                // KEY shadow: đậm ở mép trên (y âm)
                .shadow(color: .black.opacity(0.14), radius: 16, x: 0, y: -10)
                // AMBIENT shadow: rất nhẹ phía dưới cho tự nhiên
                .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
                // SOFT colored: chút “haze” ở trên (tùy thích)
                .shadow(color: Color(hex: "#345091").opacity(0.05), radius: 24, x: 0, y: -6)
        )
        .frame(maxWidth: .infinity, minHeight: 84) 
    }
}
