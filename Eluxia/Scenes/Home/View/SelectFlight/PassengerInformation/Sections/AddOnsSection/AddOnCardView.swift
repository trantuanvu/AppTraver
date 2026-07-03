

import SwiftUI

struct AddOnCardView: View {
    @Binding var item: AddOnModel
    var summaryText: String? = nil      // ví dụ: "41.00" hoặc "41.00 USD"
    var countText: String? = nil        // ví dụ: "2 passengers"
    var onChoose: () -> Void

    @EnvironmentObject var vm: PassengerInfoViewModel

    // MARK: - Helpers

    private var isMeal: Bool { item.title == "Meal" }
    private var isBaggage: Bool { item.title == "Baggage" }

    private var isSupported: Bool {
        if isMeal {
            return vm.hasMealExtraService
        }

        if isBaggage {
            return vm.hasBaggageExtraService
        }

        return true
    }

    // Subtitle luôn có, text đổi theo trạng thái
    private var baseSubtitle: String {
        if !isSupported {
            if isMeal {
                return "Meal selection isn't supported for your flight(s)"
            } else if isBaggage {
                return "Extra baggage isn't supported for your flight(s)"
            } else {
                return item.subtitle
            }
        } else {
            if isMeal {
                return "Enjoy new food and drinks on board."
            } else if isBaggage {
                return "Need extra baggage for your flight? Buy now for the best price."
            } else {
                return item.subtitle
            }
        }
    }
    
    private var hasSelection: Bool {
        if isMeal {
            return vm.lastMealSelectedCount > 0
        }

        if isBaggage {
            return vm.lastBaggageSelectedCount > 0
        }

        return false
    }
    
    /// Parse số từ summaryText để check > 0.0
    private var summaryAmount: Double {
        let raw = summaryText ?? ""
        let numeric = raw.filter { "0123456789.".contains($0) }
        return Double(numeric) ?? 0.0
    }

    private var hasSummaryAmount: Bool {
        summaryText != nil
    }

    private var shouldShowButton: Bool {
        if isMeal { return vm.hasMealExtraService }
        if isBaggage { return vm.hasBaggageExtraService }
        return true
    }

    private var buttonTitle: String {
        hasSelection ? "Change selection" : "Choose"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // ===== TITLE + SUBTITLE =====
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(hex: "#081B2F"))

                Text(baseSubtitle)
                    .font(.system(size: 16))
                    .foregroundColor(
                        isSupported
                        ? Color(hex: "#081B2F").opacity(0.9)
                        : Color(hex: "#D97706")
                    )

                // ===== SUMMARY (chỉ thêm khi đã chọn & amount > 0) =====
                if isSupported, hasSelection  {
                    HStack {
                        if let countText, !countText.isEmpty {
                            Text(countText)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "#345091"))
                        }
                        Spacer()
                        if let summaryText, !summaryText.isEmpty {
                            Text(summaryText)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "#16A34A"))
                        }
                    }
                    .padding(.top, 2)
                }
            }

            // ===== BUTTON =====
            if shouldShowButton {
                Button(action: onChoose) {
                    Text(buttonTitle)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(height: 40)
                        .frame(minWidth: 92)
                        .padding(.horizontal, hasSelection ? 24 : 16)
                        .background(Color(hex: "#F59E0B"))
                        .cornerRadius(12)
                }
                // Nếu không có summary → đẩy button sát hơn chút cho đẹp
                .padding(.top, hasSelection ? 0 : 4)
            }

            // ===== IMAGE =====
            Image(item.imageName)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, minHeight: 180)
                .frame(height: 200)
                .clipped()
                .cornerRadius(8)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
    }
}
