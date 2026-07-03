

import SwiftUI

struct RoundTripView: View {
    @Binding var showTravelerSheet: Bool
    @Binding var showPassengerSheet: Bool
    @Binding var showCabinClassSheet: Bool
    @State private var showDatePicker = false
    @State private var isSelectingFrom: Bool = true
    @State private var showCitySheet: Bool = false
    @State private var selectedDateTab: DatePickerBottomSheetView.Tab = .depart

    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var sf: SelectFlightViewModel
    @EnvironmentObject var airportVM: AirportSearchViewModel
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @Environment(\.modelContext) private var ctx
    

    var outboundFlight: FlightSegment?
    var returnFlight: FlightSegment?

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
                            .frame(width: 28, height: 28)
                            .background(Color.white)
                            .cornerRadius(14)
                            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                    }
                    .position(x: geo.size.width - 20,
                              y: geo.size.height / 2)
                }
            }
            .frame(height: 116)

            // MARK: - Depart & Return
            HStack(spacing: 8) {
                buttonWithIconText(title: "Depart",
                                   text: homeVM.formattedDate(homeVM.departDate),
                                   iconName: "calendar_") {
                    selectedDateTab = .depart
                    showDatePicker = true
                }

//                buttonWithIconText(title: "Return",
//                                   text: homeVM.returnDate != nil ? homeVM.formattedDate(homeVM.returnDate!) : "Select date",
//                                   iconName: "calendar_") {
//                    selectedDateTab = .arrive
//                    showDatePicker = true
                
                buttonWithIconText(
                    title: "Return",
                    text: homeVM.returnDate != nil
                        ? homeVM.formattedDate(homeVM.returnDate!)
                        : "Select date",
                    iconName: "calendar_"
                ) {
                    // 🔥 FIX CORE
                    let minReturn = Calendar.current.date(byAdding: .day, value: 2, to: homeVM.departDate)!

                    if homeVM.returnDate == nil || homeVM.returnDate! < minReturn {
                        homeVM.returnDate = minReturn
                    }

                    selectedDateTab = .arrive
                    showDatePicker = true
                
                }
            }

            // MARK: - Traveler & Class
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

                homeVM.tripType = .roundTrip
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
        .sheet(isPresented: $showDatePicker) {
            DatePickerBottomSheetView(
                departDate: $homeVM.departDate,
                arriveDate: $homeVM.returnDate,
                isPresented: $showDatePicker,
                showTwoSegments: true, // round trip
                initialTab: selectedDateTab,
                allowPastDates: false
            )
        }
        .onAppear {
            let minReturn = Calendar.current.date(byAdding: .day, value: 2, to: homeVM.departDate)!

            if homeVM.returnDate == nil || homeVM.returnDate! < minReturn {
                homeVM.returnDate = minReturn
            }
        }
    }

    // MARK: - From / To (Title trên, Icon + City/Code nằm ngang dưới)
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

    // MARK: - Depart / Passenger / Class Button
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
                        .minimumScaleFactor(0.8)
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

    // MARK: - Search Button
    private func searchButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image("home_search")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Color(hex: "#3A6BB2"))
            .cornerRadius(12)
        }
    }
}
