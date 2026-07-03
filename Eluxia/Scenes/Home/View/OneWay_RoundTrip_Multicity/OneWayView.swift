


import SwiftUI

struct OneWayView: View {
    @Binding var showTravelerSheet: Bool
    @Binding var showPassengerSheet: Bool      // ✅ new
    @Binding var showCabinClassSheet: Bool 
    @State private var showDatePicker = false
    @EnvironmentObject var homeVM: HomeViewModel
    @State private var isSelectingFrom: Bool = true
    @State private var showCitySheet: Bool = false
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var sf: SelectFlightViewModel
    @EnvironmentObject var airportVM: AirportSearchViewModel
    @Environment(\.modelContext) private var ctx
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    var outboundFlight: FlightSegment?
    let onSearch: @Sendable () async -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Spacer().frame(height: 8)
            
            // MARK: - From / To with Swap Button
            ZStack {
                VStack(spacing: 8) {
                    buttonFromTo(title: "From",
                                 code: homeVM.flights.first?.fromCode ?? "Origin",
                                 city: homeVM.flights.first?.fromCity ?? "Select a city",
                                 iconName: "airplane") {
                        isSelectingFrom = true
                        showCitySheet = true
                    }
                    
                    buttonFromTo(title: "To",
                                 code: homeVM.flights.first?.toCode ?? "Destination",
                                 city: homeVM.flights.first?.toCity ?? "Select a city",
                                 iconName: "airplane") {
                        isSelectingFrom = false
                        showCitySheet = true
                    }
                }
                .frame(maxWidth: .infinity)
                
                GeometryReader { geo in
                    Button(action: {
                        if let segment = homeVM.flights.first {
                            homeVM.swapLocations(for: segment)
                        }
                    }) {
                        Image("from_to")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 32, height: 32)
                            .background(Color.white)
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                    }
                    .position(x: geo.size.width - 24, // canh sát bên phải
                              y: geo.size.height / 2) // nằm giữa chiều cao 2 button
                }
            }
            .frame(height: 116) // 52 + 8 + 52 = 112 ~ 116 thêm padding
            
            // MARK: - Depart
            buttonWithIconText(title: "Depart",
                               text: homeVM.formattedDate(homeVM.departDate),
                               iconName: "calendar_") {
                showDatePicker = true
            }
            
            // MARK: - Passenger & Class
            HStack(spacing: 8) {
                buttonWithIconText(title: "Passengers",
                                   text: homeVM.travelerText,
                                   iconName: "user_multiple") {
                    showPassengerSheet = true
                }
               
                buttonWithIconText(title: "Class",
                                   text: homeVM.cabinClass,
                                   iconName: "chair_barber") {
                    showCabinClassSheet = true
                }
                
            }
            
            // MARK: - Direct Flights Only

            
            Button(action: {
                homeVM.directFlightsOnly.toggle()
            }) {
                HStack(spacing: 8) {
                    
                    ZStack {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(homeVM.directFlightsOnly ? Color(hex: "#3A6BB2") : Color.white)
                            .frame(width: 20, height: 20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(Color(hex: "#3F95DB"), lineWidth: 1)
                            )
                        
                        if homeVM.directFlightsOnly {
                            Image(systemName: "checkmark")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 12, height: 12)
                                .foregroundColor(.white)
                        }
                    }
                    
                    Text("Direct flights only")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#0E2633"))
                    
                    Spacer()
                }
            }
            .buttonStyle(.plain)
      
            .padding(.top, 4)
            
            // MARK: - Search
            searchButton(title: "Search") {
                if let msg = homeVM.searchValidationMessage() {
                    homeVM.showValidation(msg)
                    return
                }
                homeVM.tripType = .oneWay
                homeVM.currentSessionId = nil
                homeVM.selectedSegmentIndex = 0
                homeVM.lastSearchHasResults = nil
                // 🔥 ADD
                homeVM.shouldReloadDepartOnAppear = true
                Task {
                    await MainActor.run {
                        passengerVM.resetForNewTrip()
                        sf.prepareForNewSearch(resetSession: true)
                    }
                    await onSearch()
                }
            }
            .frame(maxWidth: .infinity)
            .environmentObject(bookingRouter)
            
            Spacer()
        }
     
        
        .padding(.bottom, 8)
        .padding(.horizontal, 12)
        .sheet(isPresented: $showCitySheet) {
            if homeVM.flights.indices.contains(0) {
                DestinationView(
                    isPresented: $showCitySheet,
                    selectedCode: isSelectingFrom ? $homeVM.flights[0].fromCode : $homeVM.flights[0].toCode,
                    selectedCity: isSelectingFrom ? $homeVM.flights[0].fromCity : $homeVM.flights[0].toCity,
                    isSelectingFrom: isSelectingFrom,
                    title: isSelectingFrom ? "Origin" : "Destination"
                ) { fromCode, fromCity, toCode, toCity in
                    homeVM.flights[0].fromCode = fromCode
                    homeVM.flights[0].fromCity = fromCity
                    homeVM.flights[0].toCode = toCode
                    homeVM.flights[0].toCity = toCity
                    showCitySheet = false
                }
                .environmentObject(homeVM)
                .environmentObject(airportVM)
            }
        }
//        .sheet(isPresented: $showDatePicker) {
//            DatePickerBottomSheetView(
//                departDate: $homeVM.departDate,
//                arriveDate: $homeVM.returnDate,
//                isPresented: $showDatePicker,
//                showTwoSegments: false,
//                initialTab: .depart,
//                allowPastDates: false
//            )
//        }
        
        .sheet(isPresented: $showDatePicker) {
            DatePickerBottomSheetView(
                departDate: $homeVM.departDate,
                arriveDate: .constant(nil),   // FIX
                isPresented: $showDatePicker,
                showTwoSegments: false,
                initialTab: .depart,
                allowPastDates: false
            )
        }
        
    }
    
    // MARK: - From / To

    private func buttonFromTo(title: String, code: String, city: String, iconName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                
                // Title ở trên
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(hex: "#A1A1AA"))
                
                // HStack chứa Icon + City + Code nằm ngang
                HStack(spacing: 4) {
                    
                    Image(iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                    
                    Text(city)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(city == "Select a city" ? Color(hex: "#6B7280") : Color(hex: "#0E2633"))
                    
                    Text(code)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor((code == "Origin" || code == "Destination") ? Color(hex: "#6B7280") : Color(hex: "#6B7280"))
                    
                    Spacer()
                }
            }
            .padding(.horizontal, 8)
            .frame(height: 52)
            .background(Color(hex: "#F9FAFB"))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
            )
        }
        .frame(maxWidth: .infinity)
    }
    
    
    
    
    // MARK: - Depart / Passenger / Class
    private func buttonWithIconText(title: String, text: String, iconName: String, action: (() -> Void)? = nil) -> some View {
        Button(action: { action?() }) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(hex: "#A1A1AA"))
                
                HStack(spacing: 4) {
                    Image(iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                    Text(text)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#0E2633"))
                        .lineLimit(1)
                       
                    Spacer()
                }
            }
            .padding(.horizontal, 8)
            .frame(height: 52)
            .background(Color(hex: "#F9FAFB"))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: "#E5E7EB"), lineWidth: 1))
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Search
    private func searchButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image("home_search").resizable().scaledToFit().frame(width: 16, height: 16)
                Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(.white)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Color(hex: "#3A6BB2"))
            .cornerRadius(12)
        }
    }
}






















