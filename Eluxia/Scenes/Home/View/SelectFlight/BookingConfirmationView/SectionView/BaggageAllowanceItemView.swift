


import SwiftUI
import SDWebImageSwiftUI

struct BaggageAllowanceItemView: View {
    let baggage: ExtraDetail
    private let fallbackAsset = "vietnam_airlines_logo"

    private var routeText: String {
        let org = baggage.orgAirportCode ?? "--"
        let des = baggage.desAirportCode ?? "--"
        return "\(org) - \(des)"
    }

    private var cabinText: String {
        baggage.cabinBaggage?.isEmpty == false
        ? "Cabin: \(baggage.cabinBaggage!)"
        : "Cabin: -"
    }

    private var checkedText: String {
        baggage.checkingBaggage?.isEmpty == false
        ? "Checked: \(baggage.checkingBaggage!)"
        : "Checked: -"
    }

    private var mealsSafe: [String] {
        baggage.meals ?? []
    }

    private var airlineIconURL: URL? {
        if let link = baggage.airlines?.iconLink, !link.isEmpty {
            return URL(string: link)
        }
        return nil
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {

            // ✔ LOGO – nhỏ gọn hơn
            Group {
                if let url = airlineIconURL {
                    WebImage(url: url)
                        .resizable()
                        .scaledToFit()
                } else {
                    Image(fallbackAsset)
                        .resizable()
                        .scaledToFit()
                }
            }
            .frame(width: 48, height: 48)
            .padding(.top, 2)

            // ✔ CONTENT
            VStack(alignment: .leading, spacing: 6) {

                // Route
                Text(routeText)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(hex: "#1E293B"))

                // Cabin
                HStack(spacing: 6) {
                    Image("cabinBaggage")
                        .resizable()
                        .frame(width: 14, height: 14)

                    Text(cabinText)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#1E293B"))
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)
                        
                }

                // Checked
                HStack(spacing: 6) {
                    Image("checkedBaggage")
                        .resizable()
                        .frame(width: 14, height: 14)

                    Text(checkedText)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#1E293B"))
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)
                      
                }

                // ✔ MEAL – cho multiline (đúng UX)
                if !mealsSafe.isEmpty {
                    HStack(alignment: .top, spacing: 6) {
                        Image("booking_information_meal")
                            .resizable()
                            .frame(width: 14, height: 14)
                            .padding(.top, 2)

                        (
                            Text("Meal: ")
                                .font(.system(size: 12, weight: .semibold))
                            +
                            Text(mealsSafe.joined(separator: "; "))
                                .font(.system(size: 12, weight: .medium))
                        )
                        .foregroundColor(Color(hex: "#1E293B"))
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .padding(.leading, 12)
        .padding(.trailing, 8)   // ✔ GIẢM padding phải (rất quan trọng)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
        )
    }
}
