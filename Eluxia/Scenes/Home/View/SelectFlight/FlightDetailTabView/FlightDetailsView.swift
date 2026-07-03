



import SwiftUI

struct FlightDetailsView: View {
    @EnvironmentObject var vm: SelectFlightViewModel
    @Binding var isPresented: Bool

    @State private var selectedIndex: Int = 0
    @State private var currentLoadingState: LoadingState = .flightDetails

    /// Điều khiển ẩn/hiện tab Price (nếu cần)
    var showPriceTab: Bool = true
    // NEW: inset ngoài để không dính mép màn hình (nếu muốn)
    var outerHorizontalInset: CGFloat? = nil

    // MARK: - Tabs
    private var tabs: [String] {
        showPriceTab
        ? ["Flight details", "Price details", "Fare rule"]
        : ["Flight details", "Fare rule"]
    }

    private enum TabKind { case details, price, fare }
    private func tabKind(for index: Int) -> TabKind {
        if showPriceTab {
            return [.details, .price, .fare][index]
        } else {
            return [.details, .fare][index]
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            segmented
            Divider()
            contentForSelectedTab()
                .padding(16)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.white)
        .cornerRadius(20, corners: [.topLeft, .topRight])
        .shadow(color: Color.black.opacity(0.15), radius: 12, x: 0, y: 4) // NEW: sheet nổi hơn
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.horizontal, outerHorizontalInset ?? 0)                   // NEW: lề 2 bên nếu truyền vào
        .edgesIgnoringSafeArea(.bottom)
        .transition(.move(edge: .bottom).combined(with: .opacity))

        // ✅ Trigger 1 lần khi đổi tab
        .task(id: selectedIndex) {
            switch tabKind(for: selectedIndex) {
            case .price: await MainActor.run { vm.loadPriceDetailsIfNeeded() }
            case .fare:  await MainActor.run { vm.loadFareRulesIfNeeded() }
            case .details: break
            }
        }

        // ✅ Trigger 1 lần khi đổi flight (đang đứng ở Price/Fare thì nạp đúng item mới)
        .task(id: vm.selectedDetailFlightItem?.flightId) {
            guard vm.selectedDetailFlightItem != nil else { return }
            switch tabKind(for: selectedIndex) {
            case .price: await MainActor.run { vm.loadPriceDetailsIfNeeded() }
            case .fare:  await MainActor.run { vm.loadFareRulesIfNeeded() }
            case .details: break
            }
        }

        // (tuỳ chọn) khi mở sheet details luôn về tab đầu
        .onChange(of: vm.activeSheet) { _, s in
            if s == .details, selectedIndex >= tabs.count { selectedIndex = 0 }
        }
    }

    // MARK: - Header
    private var header: some View {
        ZStack {
            Text("Flight details")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))
                .frame(maxWidth: .infinity, alignment: .center)

            HStack {
                Spacer(minLength: 0)
                Button { vm.activeSheet = .none } label: {
                    Text("Cancel")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#345091"))
                        .frame(minWidth: 60, minHeight: 44, alignment: .trailing)
                }
                .contentShape(Rectangle())
                .padding(.trailing, 12) // đừng để sát mép
            }
        }
        .padding(.top, 16)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }
    
    
    // MARK: - Segmented (giữ layout cũ: mỗi tab full cell, nhưng tab được chọn có "đệm trong" + nền)
 
    private var segmented: some View {
        HStack {
            Spacer(minLength: 16)

            ZStack {
                // Thanh chung (bar)
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color(hex: "#EBEDF4"), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.12), radius: 6, x: 0, y: 3)

                // Các tab lọt lòng bên trong
                HStack(spacing: 6) {
                    ForEach(0..<tabs.count, id: \.self) { index in
                        Button {
                            withAnimation(.easeInOut) { selectedIndex = index }
                        } label: {
                            ZStack {
                                if selectedIndex == index {
                                    // nền của tab đang chọn (padding nhỏ để tạo “lọt lòng”)
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(Color(hex: "#EBEDF4"))
                                        .padding(2)
                                        .shadow(color: Color.black.opacity(0.08), radius: 3, x: 0, y: 1)
                                }

                                Text(tabs[index])
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(
                                        selectedIndex == index ? Color(hex: "#345091") : Color(hex: "#7A85B9")
                                    )
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.9)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 6)
                            }
                            // Hai tab luôn chia đều, không “phình to”
                            .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 6)   // chừa mép trong thanh chung
                .padding(.vertical, 4)
            }
            .frame(height: 52)

            Spacer(minLength: 16)
        }
        .padding(.bottom, 8)
    }

    // MARK: - Tab contents
    @ViewBuilder
    private func contentForSelectedTab() -> some View {
        switch tabKind(for: selectedIndex) {
        case .details:
            detailsTab()
        case .price:
            priceTab()
        case .fare:
            fareRulesTab()
        }
    }

    @ViewBuilder
    private func detailsTab() -> some View {
        if vm.isLoadingDetails {
            LoadingDetailsView(loadingState: currentLoadingState)
        } else if let err = vm.detailsError {
            errorBlock(
                message: err,
                retry: {
                    if let item = vm.selectedDetailFlightItem {
                        vm.openDetails(for: item)
                    }
                },
                onDone: {
                    vm.activeSheet = .none
                }
            )
        } else {
            FlightDetailTabView(
                flights: vm.detailSegments,
                selectedFlight: .constant(nil),
                onDone: { vm.activeSheet = .none }
            )
        }
    }


    
    @ViewBuilder
    private func priceTab() -> some View {
        if vm.isLoadingPrice {
            LoadingDetailsView(loadingState: .price)
        } else if let err = vm.priceError {
            errorBlock(
                message: err,
                retry: { vm.loadPriceDetailsIfNeeded() },
                onDone: { vm.activeSheet = .none }
            )
        } else {
            PriceDetailTabView(
                items: vm.priceItems,
                onDone: { vm.activeSheet = .none },
                totalText: vm.priceTotalText
            )
        }
    }

    
    @ViewBuilder
    private func fareRulesTab() -> some View {
        if vm.isLoadingFare {
            LoadingDetailsView(loadingState: .fareRules)
        } else if let err = vm.fareError {
            errorBlock(
                message: err,
                retry: { vm.loadFareRulesIfNeeded(force: true) },
                onDone: { vm.activeSheet = .none }
            )
        } else {
            FareRuleTabView(
                items: vm.fareItems,
                onDone: { vm.activeSheet = .none }
            )
        }
    }


    private func errorBlock(
        message: String,
        retry: @escaping () -> Void,
        onDone: @escaping () -> Void
    ) -> some View {
        // Đổi title theo tab hiện tại
        let title: String
        switch tabKind(for: selectedIndex) {
        case .details:
            title = "Unable to fetch flight details"
        case .price:
            title = "Unable to fetch price details"
        case .fare:
            title = "Unable to fetch fare rule"
        }

        return VStack(spacing: 16) {
            Spacer(minLength: 0)

            VStack(spacing: 12) {
                Image("alert_search")
                    .resizable()
                    .frame(width: 120, height: 120)
                    .scaledToFit()

                Text(title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color(hex: "#1E293B"))
                    .multilineTextAlignment(.center)

                Text("Please try again later")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(Color(hex: "#1E293B"))
                    .multilineTextAlignment(.center)

                HStack(spacing: 12) {
                    Button("Retry", action: retry)
                        .buttonStyle(.borderedProminent)

                    Button("Done") {
                        onDone()
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#345091"))
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .padding(16)
    }


}

