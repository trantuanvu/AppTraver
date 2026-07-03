

// ✅ NEW FILE: AddOnsSummaryFromAPI.swift
import SwiftUI

struct AddOnsSummaryFromAPI: View {
    let baggageQty: Int
    let baggageAmount: Double
    let mealQty: Int
    let mealAmount: Double
    let currencyCode: String
    @State private var isExpanded = false

    var totalAddOns: Double { baggageAmount + mealAmount }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Add-ons").font(.system(size: 14, weight: .medium)).foregroundColor(Color(hex: "#0F1330"))
                Spacer()
                Text(PriceUtils.formatPrice(currencyCode: currencyCode, amount: totalAddOns))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                Button { withAnimation { isExpanded.toggle() } } label: {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down").foregroundColor(Color(hex: "#345091"))
                }
            }
            if isExpanded {
                VStack(spacing: 8) {
                    if baggageQty > 0 || baggageAmount > 0 {
                        HStack {
                            Text("Baggage (x\(baggageQty))").foregroundColor(Color(hex: "#71717A")).font(.system(size: 14, weight: .medium))
                            Spacer()
                            Text(PriceUtils.formatPrice(currencyCode: currencyCode, amount: baggageAmount))
                                .font(.system(size: 14, weight: .medium)).foregroundColor(Color(hex: "#0F1330"))
                        }
                    }
                    if mealQty > 0 || mealAmount > 0 {
                        HStack {
                            Text("Meal (x\(mealQty))").foregroundColor(Color(hex: "#71717A")).font(.system(size: 14, weight: .medium))
                            Spacer()
                            Text(PriceUtils.formatPrice(currencyCode: currencyCode, amount: mealAmount))
                                .font(.system(size: 14, weight: .medium)).foregroundColor(Color(hex: "#0F1330"))
                        }
                    }
                }
                .padding(.leading, 8)
            }
            DashedDividerPriceDetails(color: Color(hex: "#B4A4CB"), dash: [6,3]).padding(.top, 8)
        }
    }
}
