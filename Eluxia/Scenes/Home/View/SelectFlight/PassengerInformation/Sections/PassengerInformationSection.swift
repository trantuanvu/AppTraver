//
//  PassengerInformationSection.swift
//  Eluxia
//
//  Created by admin on 29/9/25.
//

import SwiftUI


struct PassengerInformationSection: View {
    @EnvironmentObject var homeVM: HomeViewModel
    @State private var showPassengerSheet: Bool = false
    @State private var selectedPassenger: String? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            
            // Title
            Text("Passenger information")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(hex: "#0F1330"))
                .padding(.horizontal, 20)
            
            // Items
            VStack(alignment: .center, spacing: 20) {
                ForEach(passengerList(), id: \.self) { passenger in
                    Button(action: {
                        selectedPassenger = passenger
                        showPassengerSheet = true
                    }) {
                        HStack(spacing: 8) {
                            Image("plus")
                                .resizable()
                                .frame(width: 16, height: 16)
                            
                            Text(passenger)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .frame(height: 48)
                        .background(Color(hex: "#FF98B2"))
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .sheet(isPresented: $showPassengerSheet) {
            if let passenger = selectedPassenger {
                // 👇 mở TravelerView làm Passenger sheet
                TravelerView(isPresented: $showPassengerSheet)
                    .environmentObject(homeVM)
            }
        }
    }
    
    /// Generate list: Add adult 1, Add child 2, ...
    private func passengerList() -> [String] {
        var list: [String] = []
        
        // Adults
        if homeVM.adults > 0 {
            for i in 1...homeVM.adults {
                list.append("Add adult \(i)")
            }
        }
        // Children
        if homeVM.children > 0 {
            for i in 1...homeVM.children {
                list.append("Add child \(i)")
            }
        }
        // Infants
        if homeVM.infants > 0 {
            for i in 1...homeVM.infants {
                list.append("Add infant \(i)")
            }
        }
        
        return list
    }
}


