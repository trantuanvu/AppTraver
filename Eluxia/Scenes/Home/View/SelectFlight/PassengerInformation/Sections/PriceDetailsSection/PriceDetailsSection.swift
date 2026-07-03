


import SwiftUI

enum PriceSource {
    case viewModel
    case bookingConfirmation(BookingPriceDetail)
}

struct PriceDetailsSection: View {
    @EnvironmentObject var vm: PassengerInfoViewModel
    private let footerHeight: CGFloat = 76
    
    let priceSource: PriceSource

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - HEADER (tap để expand/collapse)
            HStack(spacing: 12) {
                Text("Price details")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(hex: "#0F1330"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
                    .layoutPriority(1)

                Spacer()

                // Khi collapse: show tổng ngay header
                if !vm.isPriceExpanded {
                    HStack(spacing: 4) {

//                        Text(PriceUtils.formatPrice(currencyCode: vm.priceCurrency,
//                                                    amount: vm.priceTotalAmount))
                        Text(PriceUtils.formatPrice(currencyCode: vm.priceCurrency,
                                                    amount: totalAmount))
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(hex: "#345091"))

                    }
                    .lineLimit(1)
                }

                Image(vm.isPriceExpanded ? "chevron_up" : "chevron_down")
                    .resizable()
                    .frame(width: 18, height: 18)
            }
            .padding(.horizontal, 16)   // giống các section khác
            .padding(.vertical, 12)
            .contentShape(Rectangle())
            .onTapGesture { vm.isPriceExpanded.toggle() }

            // MARK: - CONTENT (chỉ khi expand)
            if vm.isPriceExpanded {
                VStack(spacing: 12) {
                    // Các dòng price từ API
                    ForEach(vm.priceLines.indices, id: \.self) { i in
                        PriceDetailItemRowAPI(line: vm.priceLines[i])
                    }

                    // Add-ons: baggage + meal
                    if vm.priceBaggageQuantity > 0 ||
                        vm.priceMealQuantity > 0 ||
                        vm.priceBaggageTotalAmount > 0 ||
                        vm.priceMealTotalAmount > 0 {
                        AddOnsSummaryFromAPI(
                            baggageQty: vm.priceBaggageQuantity,
                            baggageAmount: vm.priceBaggageTotalAmount,
                            mealQty: vm.priceMealQuantity,
                            mealAmount: vm.priceMealTotalAmount,
                            currencyCode: vm.priceCurrency
                        )
                    }

                    // Service fee > 0 mới show
                    if vm.priceServiceFee > 0 {
                        ServiceFeeItemView(
                            currencyCode: vm.priceCurrency,
                            serviceFee: vm.priceServiceFee
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 8)

                // MARK: - FOOTER TOTAL
                ZStack {
                    Color.white

                    HStack {
                        Text("Total")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F1330"))

                        Spacer()

//                        Text(PriceUtils.formatPrice(
//                            currencyCode: vm.priceCurrency,
//                            amount: vm.priceTotalAmount
//                        ))
                        Text(PriceUtils.formatPrice(
                            currencyCode: vm.priceCurrency,
                            amount: totalAmount
                        ))
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))

                    }
                    .padding(.horizontal, 16)
                }
                .frame(height: footerHeight)
                .cornerRadius(16, corners: [.bottomLeft, .bottomRight])
            }
        }
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
        // ❌ BỎ dòng này đi để nó không tự nở full ngang parent
        // .frame(maxWidth: .infinity)
        .animation(
            .spring(response: 0.25, dampingFraction: 0.9),
            value: vm.isPriceExpanded
        )
    }
    
    private var currencyCode: String {
        switch priceSource {
        case .viewModel:
            return vm.priceCurrency ?? "USD"
        case .bookingConfirmation(let detail):
            return detail.currencyCode ?? "USD"
        }
    }

    private var totalAmount: Double {
        switch priceSource {
        case .viewModel:
            return vm.priceTotalAmount ?? 0
        case .bookingConfirmation(let detail):
            return detail.totalAmount ?? 0
        }
    }

}


