
////
////  TicketCardFromUpPrice.swift
////  Eluxia
////
////  Created by admin on 14/10/25.
////

import SwiftUI
import SDWebImageSwiftUI

enum LegMode { case depart, return_ }

struct TicketCardFromUpPrice: View {
    let card: TicketTypeModel
    var context: FlightCardContext = .yourFlight
    var leg: LegMode? = nil
    var onViewDetails: (() -> Void)? = nil
    var onTap: (() -> Void)? = nil
    var chipColor: Color? = nil
    var showLegChip: Bool = true
    private let fallbackAsset = "vietnam_airlines_logo"  // Logo mặc định khi không có URL
//#f0adbc
    //#345091
    var body: some View {
        let finalChipColor: Color = {
            if let chipColor { return chipColor }
           return (context == .passengerInfo) ? Color(hex: "#3A6BB2") : Color(hex: "#3A6BB2")
           
        }()

        ZStack {
            TicketBackground3D_1(
                dividerRatio: 0.70,
                dividerColor: context.dividerColor
            )
            VStack(spacing: 8) {
                // Airline row
                HStack {
                    HStack(spacing: 8) {
                        
                        AirlineLogoBox(
                                urlString: card.iconLink?.trimmingCharacters(in: .whitespacesAndNewlines),
                                fallbackAsset: fallbackAsset,
                                rowHeight: 24,   // chiều cao ô logo
                                boxWidth: 40     // rộng ô logo
                                )

                        // --- BẮT ĐẦU: Tách "(Operated by ...)" ---
                        let (airlineTitle, operatedByText) = splitOperatedBy(card.title)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(airlineTitle)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color(hex: "#345091"))
                                .lineLimit(1)
                                .truncationMode(.tail)

                            if let operatedByText {
                                Text(operatedByText) // ví dụ: "(Operated by Pacific)"
                                    .font(.system(size: 8, weight: .regular))
                                    .foregroundColor(Color(hex: "#345091"))
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                            }
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        // --- KẾT THÚC ---
                    }

                    Spacer()

                    if showLegChip, let leg {
                        Text(leg == .depart ? "Depart" : "Return")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(finalChipColor)
                            .clipShape(Capsule())
                    }
                }

                // Points
                HStack(alignment: .top, spacing: 4) {
                    FlightPointView_(
                        date: card.departDateText!,
                        time: card.departTimeText!,
                        city: card.departCity!,
                        code: card.departCode!,
                        context: context
                    )
                    FlightPathView_(
                        stops: card.stops ?? "",
                        stopDuration: card.stopDurationText!
                    )
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .layoutPriority(0)

                    FlightPointView_(
                        date: card.arriveDateText!,
                        time: card.arriveTimeText!,
                        city: card.arriveCity!,
                        code: card.arriveCode!,
                        context: context
                    )
                }
                .padding(.bottom, 4)

                // Bottom
                HStack {
                    Button(action: { onViewDetails?() }) {
                        HStack(spacing: 4) {
                            Text("View details")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#71717A"))
                                .padding(.leading,4)
                              
                            Spacer()
                            Image("nav_detail")
                                .resizable()
                                .frame(width: 30, height: 30)
                        }
                        .padding(.top, 16)
                    }
                }
                .padding(.top, 13)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .frame(height: 176)
        .onTapGesture { onTap?() }
    }
}

// MARK: - Helper
/// Tách tiêu đề hãng thành 2 phần:
/// - airlineTitle: phần chính (VD: "Vietnam Airlines")
/// - operatedByText: phần operated nếu có (VD: "(Operated by Pacific)")
private func splitOperatedBy(_ title: String) -> (String, String?) {
    let normalized = title.trimmingCharacters(in: .whitespacesAndNewlines)

    // Case 1: Có ngoặc "(Operated by"
    if let range = normalized.range(of: "(Operated by", options: [.caseInsensitive]) {
        let main = normalized[..<range.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
        let tail = normalized[range.lowerBound...].trimmingCharacters(in: .whitespacesAndNewlines)
        return (String(main), String(tail))
    }

    // Case 2: Không có ngoặc nhưng có "Operated by"
    if let range2 = normalized.range(of: "Operated by", options: [.caseInsensitive]) {
        let main = normalized[..<range2.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
        let suffix = normalized[range2.lowerBound...].trimmingCharacters(in: .whitespacesAndNewlines)
        return (String(main), "(\(suffix))")
    }

    // Case 3: Không có "Operated by"
    return (normalized, nil)
}
