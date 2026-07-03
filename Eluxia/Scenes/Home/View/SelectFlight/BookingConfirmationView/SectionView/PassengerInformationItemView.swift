//

import SwiftUI

struct PassengerInformationItemView: View {
    let passenger: Passenger

    // MARK: - Helpers

    private var typeDisplay: String {
        if let raw = passenger.type,
           let code = PassengerCode(rawValue: raw) {
            return code.displayName
        }
        return "Passenger"
    }

    private var nameDisplay: String {
        passenger.name?.isEmpty == false ? (passenger.name ?? "") : "-"
    }

    private var genderDisplay: String {
        guard let g = passenger.gender?.uppercased() else { return "-" }
        switch g {
        case "M": return "Male"
        case "F": return "Female"
        default:  return g
        }
    }

    private var extraDetailsSafe: [ExtraDetail] {
        passenger.extraDetails ?? []
    }

    var body: some View {
        VStack {
            VStack(spacing: 0) {

                // HEADER
                HStack(spacing: 8) {
                    // Adult / Child / Infant
                    Text(typeDisplay)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)      
                        .background(Color(hex: "#3A6BB2"))
                        .clipShape(Capsule())
                    
                    // Name
                    Text(nameDisplay)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#1E293B"))
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .padding(.leading, 30)

                    Spacer()

                    // Gender
                    Text(genderDisplay)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#4B5563"))
                }
                .padding(.horizontal, 16)
                .frame(height: 60)
                .background(Color(hex: "#FFF9E6"))

                // CONTENT
                VStack(alignment: .leading, spacing: 8) {
                    if !extraDetailsSafe.isEmpty {
                        ForEach(extraDetailsSafe.indices, id: \.self) { idx in
                            BaggageAllowanceItemView(baggage: extraDetailsSafe[idx])
                        }
                    } else {
                        Text("No extra details available.")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(Color(hex: "#6B7280"))
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
            .padding(.top, 8)   // giống PaymentDetailsSectionView
        }
    }
}





