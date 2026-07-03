

import SwiftUI

struct MultiCityView: View {
    @ObservedObject var homeVM: HomeViewModel
    @Binding var showTravelerSheet: Bool
    @State private var selectedFlight: FlightSegment? = nil
  
    private let topInternalGap: CGFloat = 30
    
    @State private var showCitySheet: Bool = false
    @State private var cityFlightIndex: Int? = 0
    @State private var isSelectingFrom: Bool = true


    var body: some View {
        VStack(spacing: 20) {
            // MARK: - FLIGHTS
            ForEach(homeVM.flights.indices, id: \.self) { index in
                flightItem(flight: $homeVM.flights[index],
                           isFirst: index == 0,
                           flightCount: homeVM.flights.count,index: index)
                    .frame(width: 330,
                           height: index == 0 ? 240 : nil)
            }

            // MARK: - LAST CARD
            lastCard
                .frame(width: 330)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.bottom, 40)

      
        .sheet(isPresented: $showCitySheet) {
            if let idx = cityFlightIndex {
                DestinationView(
                    isPresented: $showCitySheet,
                    selectedCode: isSelectingFrom ? $homeVM.flights[idx].fromCode : $homeVM.flights[idx].toCode,
                    selectedCity: isSelectingFrom ? $homeVM.flights[idx].fromCity : $homeVM.flights[idx].toCity,
                    isSelectingFrom: isSelectingFrom, title: isSelectingFrom ? "Origin" : "Destination",
                    onSelectRecent: { fromCode, fromCity, toCode, toCity in
                        // Điền cả From và To cho flight
                        homeVM.flights[idx].fromCode = fromCode
                        homeVM.flights[idx].fromCity = fromCity
                        homeVM.flights[idx].toCode = toCode
                        homeVM.flights[idx].toCity = toCity

                        // Đồng thời đóng sheet
                        showCitySheet = false
                    }
                       // .environmentObject(homeVM)   // 👈 THÊM DÒNG NÀY
                )
            }
        }
        
        .sheet(item: $selectedFlight) { flight in
            if let idx = homeVM.flights.firstIndex(where: { $0.id == flight.id }) {
                DatePickerBottomSheetView(
                    departDate: $homeVM.flights[idx].departDate,
                    arriveDate: .constant(nil),
                    isPresented: Binding(
                        get: { selectedFlight != nil },
                        set: { if !$0 { selectedFlight = nil } }
                    ),
                    showTwoSegments: false,
                    initialTab: .depart,
                    allowPastDates: false
                )
            }
        }

    }

    // MARK: - FLIGHT ITEM
    private func flightItem(flight: Binding<FlightSegment>, isFirst: Bool, flightCount: Int,index:Int) -> some View {
        VStack(spacing: 12) {
            if isFirst { Spacer().frame(height: topInternalGap) }

            ZStack {
                HStack(spacing: 8) {

                    airportButton(title: "From",
                                  code: flight.wrappedValue.fromCode,
                                  city: flight.wrappedValue.fromCity) {
                        cityFlightIndex = index
                        isSelectingFrom = true
                        showCitySheet = true
                    }

                    airportButton(title: "To",
                                  code: flight.wrappedValue.toCode,
                                  city: flight.wrappedValue.toCity) {
                        cityFlightIndex = index
                        isSelectingFrom = false
                        showCitySheet = true
                    }

                }

                Button {
                    swapLocations(for: flight)
                } label: {
                    Image("from_to")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                }
                .zIndex(1)
            }

            HStack(spacing: 12) {
                departButton(title: "Depart",
                             date: formattedDate(flight.wrappedValue.departDate),
                             day: formattedDay(flight.wrappedValue.departDate)) {
                             selectedFlight = flight.wrappedValue
                         
                        
                }
                .frame(width: 248, height: 82)

                if flightCount > 2 {
                    Button {
                        if let index = homeVM.flights.firstIndex(where: { $0.id == flight.wrappedValue.id }) {
                            homeVM.flights.remove(at: index)
                        }
                    } label: {
                        Image("rash")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color(hex: "#345091"))
                            .cornerRadius(12)
                    }
                    .frame(width: 36, height: 36)
                } else {
                    Spacer().frame(width: 36, height: 36)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .top)
        .background(Color(hex: "#F2F3F8"))
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)

        
    }

    // MARK: - LAST CARD
    private var lastCard: some View {
        VStack(spacing: 12) {
            travelerAndClassButton(title: "Traveler & Class",
                                   traveler: homeVM.travelerText,
                                   type: homeVM.cabinClass) {
                withAnimation(.spring()) { showTravelerSheet = true }
            }

            HStack(spacing: 12) {
                Button {
                    // Add new flight
                    let last = homeVM.flights.last!
                    let newFlight = FlightSegment(
                        fromCode: last.toCode,
                        fromCity: last.toCity,
                        toCode: "DAD",
                        toCity: "Da Nang",
                        departDate: Calendar.current.date(byAdding: .day, value: 1, to: last.departDate) ?? Date()
                    )
                    homeVM.flights.append(newFlight)
                } label: {
                    HStack {
                        Image("addFlights")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 16, height: 16)
                        Text("Add Flights")
                            .foregroundColor(Color(hex: "#3A6BB2"))
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .frame(width: 141, height: 50)
                    .background(Color.white)
                    .cornerRadius(15)
                    .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color(hex: "#3A6BB2")))
                }

                Button {
                    print("Search pressed")
                } label: {
                    HStack {
                        Image("home_search")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 16, height: 16)
                        Text("Search")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .frame(width: 141, height: 50)
                    .background(Color(hex: "#3A6BB2"))
                    .cornerRadius(15)
                }
            }
        }
        .padding(12)
        .background(Color(hex: "#F2F3F8"))
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)
    }

    // MARK: - BUTTONS

    // --- airportButton: hiển thị placeholder đúng (Origin/Destination + "Select a city") ---
    private func airportButton(title: String, code: String, city: String, action: @escaping () -> Void) -> some View {
        // xác định đây là placeholder hay giá trị thật
        let isPlaceholderCode = (code == "Origin" || code == "Destination")
        let isPlaceholderCity = (city == "Select a city")

        return Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                // Dòng lớn (mã hoặc placeholder "Origin"/"Destination")
                
                Text(title)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(Color(hex: "#71717A"))
                
                Text(code)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isPlaceholderCode ? Color(hex: "#D4D4D8") : Color(hex: "#22252A"))

                // Dòng nhỏ (thành phố hoặc placeholder "Select a city")
                Text(city)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(isPlaceholderCity ? Color(hex: "#D4D4D8") : Color(hex: "#71717A"))
            }
            .padding(.leading, 20)
            .frame(width: 144, height: 82, alignment: .leading)
            .background(Color.white)
            .cornerRadius(15)
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color(hex: "#E5E7EB"), lineWidth: 1))
        }
    }


    private func departButton(title: String, date: String, day: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 14)).foregroundColor(Color(hex: "#71717A"))
                Text(date).font(.system(size: 16, weight: .bold)).foregroundColor(Color(hex: "#0F1330"))
                Text(day).font(.system(size: 12, weight: .semibold)).foregroundColor(Color(hex: "#71717A"))
            }
            .padding(.leading, 20)
            .frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
            .background(Color.white)
            .cornerRadius(15)
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color(hex: "#E5E7EB"), lineWidth: 1))
        }
    }

    private func travelerAndClassButton(title: String, traveler: String, type: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.system(size: 14)).foregroundColor(Color(hex: "#71717A"))
                VStack(alignment: .leading, spacing: 2) {
                    Text(traveler).font(.system(size: 16, weight: .bold)).foregroundColor(Color(hex: "#0F1330"))
                    Text(type).font(.system(size: 12, weight: .semibold)).foregroundColor(Color(hex: "#71717A"))
                }
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: 292, minHeight: 82, alignment: .leading)
            .background(Color.white)
            .cornerRadius(15)
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color(hex: "#E5E7EB"), lineWidth: 1))
        }
    }

    // MARK: - SWAP
    private func swapLocations(for flight: Binding<FlightSegment>) {
        (flight.wrappedValue.fromCode, flight.wrappedValue.toCode) = (flight.wrappedValue.toCode, flight.wrappedValue.fromCode)
        (flight.wrappedValue.fromCity, flight.wrappedValue.toCity) = (flight.wrappedValue.toCity, flight.wrappedValue.fromCity)
    }

    // MARK: - DATE FORMAT
    private func formattedDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy"
        return f.string(from: date)
    }

    private func formattedDay(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEEE"
        return f.string(from: date)
    }
}
