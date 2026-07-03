//
//
//import SwiftUI
//
private enum UIConst {
    static let cardHeight: CGFloat = 200   // <- chỉ giữ height
}

import SwiftUI
struct FlightCardView: View {
    @EnvironmentObject var vm: SelectFlightViewModel
    @EnvironmentObject var homeVM: HomeViewModel
    var onPickDate: (Date) -> Void

    private var showingReturn: Bool {
        homeVM.tripType == .roundTrip && homeVM.selectedSegmentIndex == 1
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 6)

            VStack(spacing: 0) { // ← sát hơn, tự điều khiển padding từng khối
                // Chip trên (traveler) — compact + sát HStack
                InfoChipView(text: homeVM.travelerText, compact: true)
                    .padding(.bottom, 5)

                // Khối sân bay + đường bay
                HStack(spacing: 0) {
                    AirportInfoView(
                        code: showingReturn ? (homeVM.flights.first?.toCode ?? "Dest")
                                            : (homeVM.flights.first?.fromCode ?? "Origin"),
                        city: showingReturn ? (homeVM.flights.first?.toCity ?? "Select")
                                            : (homeVM.flights.first?.fromCity ?? "Select")
                    )

                    Spacer(minLength: 10)

                    // Thu gọn chiều cao path để tổng thể gọn hơn
                    FlightPathView()
                        .frame(height: 20)

                    Spacer(minLength: 10)

                    AirportInfoView(
                        code: showingReturn ? (homeVM.flights.first?.fromCode ?? "Origin")
                                            : (homeVM.flights.first?.toCode ?? "Dest"),
                        city: showingReturn ? (homeVM.flights.first?.fromCity ?? "Select")
                                            : (homeVM.flights.first?.toCity ?? "Select")
                    )
                }

                // Chip giữa (cabin) — compact + ôm sát HStack phía trên
                InfoChipView(text: homeVM.cabinClass, compact: true)
                    .padding(.top, 3)

                // Date picker giữ khoảng cách nhỏ cho cân đối
                DateSelectorView(
                    selected: showingReturn ? (homeVM.returnDate ?? homeVM.departDate) : homeVM.departDate,
                    minDate: Calendar.current.startOfDay(for: Date()),
                    maxDate: Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date(),
                    onPick: onPickDate,
                    style: .brand
                )
                .padding(.top, 8)

                // Action bar
                ActionButtonsBar(
                    onChangeFlight: { vm.activeSheet = .changeFlight },
                    onFilter: { vm.activeSheet = .filter },
                    onSort: { vm.activeSheet = .sort },
                    selectedFilterCount: vm.selectedFilterCount(for: vm.activeMode)
                )
                .padding(.top, 6)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12) // giảm vertical để card gọn hơn
        }
        .frame(height: UIConst.cardHeight)
        .padding(.top, 10)
    }
}
