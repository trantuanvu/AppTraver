



import SwiftUI

struct FlightInfoHeaderCard: View {
    
    @EnvironmentObject var homeVM: HomeViewModel
    
    // 🔥 dùng để biết đang ở màn return
    var isReturn: Bool = false
    
    var onTap: () -> Void = {}
    var onEdit: () -> Void = {}
    
    init(
        isReturn: Bool = false,
        onTap: @escaping () -> Void = {},
        onEdit: @escaping () -> Void = {}
    ) {
        self.isReturn = isReturn
        self.onTap = onTap
        self.onEdit = onEdit
    }
    
    var body: some View {
        
        Button(action: onTap) {
            
            VStack(spacing: 6) {
                
                // MARK: - ROUTE
                HStack(alignment: .center, spacing: 8) {
                    
                    Text(fromCode)
                        .font(.system(size: 14, weight: .semibold))
                    
                    Image("arrow")
                        .resizable()
                        .frame(width: 12, height: 12)
                    
                    Text(toCode)
                        .font(.system(size: 14, weight: .semibold))
                    
                    Button(action: onEdit) {
                        Image("edidted")
                            .resizable()
                            .frame(width: 16, height: 16)
                    }
                    .padding(.leading, 4)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                
                
                // MARK: - DATE + PASSENGER
                HStack(alignment: .center, spacing: 8) {
                    
                    Text(homeVM.displayDateText)
                        .font(.system(size: 14, weight: .medium))
                    
                    Image("passenger")
                        .resizable()
                        .frame(width: 16, height: 16)
                    
                    Text("\(homeVM.passengerCount)")
                        .font(.system(size: 14, weight: .medium))
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 0)
                    .fill(Color.white)
            )
        }
        .buttonStyle(.plain)
        .padding(.vertical, 0)
    }
}


// MARK: - ROUTE LOGIC

extension FlightInfoHeaderCard {
    
    private var fromCode: String {
        
        // 🔥 RETURN SCREEN
        if isReturn,
           let flight = homeVM.selectedDepartFlight {
            
            // chiều về: destination -> origin
            return flight.arrivalCode
        }
        
        // 🔥 NORMAL SEARCH
        return homeVM.flights.first?.fromCode ?? "Origin"
    }
    
    private var toCode: String {
        
        // 🔥 RETURN SCREEN
        if isReturn,
           let flight = homeVM.selectedDepartFlight {
            
            return flight.departureCode
        }
        
        // 🔥 NORMAL SEARCH
        return homeVM.flights.first?.toCode ?? "Dest"
    }
}
