//
//  RoundTripSummaryItem.swift
//  Eluxia
//
//  Created by admin on 24/9/25.
//

import SwiftUI

struct RoundTripSummaryItem: View {
    let tagText: String      // "Depart" hoặc "Return"
    let flight: FlightItem
    var onClose: (() -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Hàng trên
            HStack(spacing: 6) {
                Text(tagText)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .frame(height: 20)
                    .background(tagText == "Depart" ? Color(hex: "#3A6BB2") : Color(hex: "#345091"))
                    .cornerRadius(10)
                
                Text(formatDate(parseDate(flight.departureDate)))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(hex: "#71717A"))
                
                Circle()
                    .fill(Color(hex: "#9CA3AF"))
                    .frame(width: 3, height: 3)
                
                Text("\(flight.departureTime) - \(flight.arrivalTime)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(hex: "#71717A"))
                
                if isNextDay(arrival: flight.arrivalTime, departure: flight.departureTime) {
                    Text("+1 day")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#27272A"))
                }
                
                Spacer()
                
                Button(action: { onClose?() }) {
                    Image("edidted")
                        .resizable()
                        .frame(width: 20, height: 20)
                        .padding(4)
                }
            }
            
            // Hàng dưới
            HStack(spacing: 6) {
                Text("\(flight.departureCode) - \(flight.arrivalCode)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(hex: "#0F1330"))
                
                Text(flight.airlineName)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color(hex: "#27272A"))
                
                Circle()
                    .fill(Color.black)
                    .frame(width: 3, height: 3)
                
                Text(PriceUtils.formatPricePerPax(currencyCode: flight.currency, amount: flight.avgPrice ?? 0))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                
                Spacer()
            }
        }
        .padding(12)
      // .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
        .frame(minHeight: 76, alignment: .leading)
        .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white)
                )
       // .cornerRadius(12)
       // .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 4)
    }
    
    // Helpers
    private func parseDate(_ dateString: String) -> Date {
        let df = DateFormatter()
        df.dateFormat = "dd MMM yyyy"   // format phải khớp với backend trả
        return df.date(from: dateString) ?? Date()
    }

    private func formatDate(_ date: Date) -> String {
        let df = DateFormatter()
        df.dateFormat = "E, dd MMM" // ví dụ: Tue, 25 Apr
        return df.string(from: date)
    }
    
    private func isNextDay(arrival: String, departure: String) -> Bool {
        let depH = Int(departure.prefix(2)) ?? 0
        let arrH = Int(arrival.prefix(2)) ?? 0
        return arrH < depH
    }
}
