

import SwiftUI

struct PassengerInformationSection: View {
    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var userSession: UserSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Title
            Text("Passenger information")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(hex: "#0F1330"))
               // .padding(.horizontal, 16)

            // Items
            VStack(alignment: .center, spacing: 8) {

                
                ForEach(passengerLabels(), id: \.self) { item in

                    let slot = passengerVM.parseSlot(from: item.title)

                    if let slot, let entry = passengerVM.entry(for: slot) {

                        PassengerInformationSummaryCard(
                            label: slot.displayLabel,
                            fullName: entry.fullNameUppercased,
                            onEdit: {
                                passengerVM.editingSlot = slot
                                passengerVM.loadForm(from: entry)
                                passengerVM.activeSheet = .passengerInfo
                            }
                        )

                    } else {

                        Button {
                            let resolvedSlot = slot ?? passengerVM.parseSlot(from: item.title)

                            passengerVM.editingSlot = resolvedSlot

                            if userSession.isLoggedIn {
                                Task {
                                    await passengerVM.fetchPassengerHistory()
                                    await MainActor.run {
                                        passengerVM.activeSheet = .passengerHistoryList
                                    }
                                }
                            } else {
                                passengerVM.loadForm(from: nil)
                                passengerVM.prefillFormIfNeededFromContact()
                                passengerVM.activeSheet = .passengerInfo
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Image("plus")
                                    .resizable()
                                    .frame(width: 16, height: 16)

                                Text("Add \(item.title)")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#3A6BB2"))
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .frame(height: 40)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#3A6BB2"), lineWidth: 1.5)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                
            }
            
            .frame(maxWidth: .infinity)
        }
        .onAppear(){
            print("SỐ LƯƠNG PASSENGER:",passengerLabels().count)
        }
        // FIX: xoá .sheet(isPresented: $showPassengerSheet) vì đã dùng activeSheet
    }


    private func passengerLabels() -> [PassengerLabelItem] {

        // CASE 1: API data
        if !passengerVM.summaryPassengers.isEmpty {

            var counters: [String: Int] = [:]

            return passengerVM.summaryPassengers.map { p in

                let type = p.type.uppercased()
                counters[type, default: 0] += 1
                let index = counters[type] ?? 1

                let displayType: String
                switch type {
                case "ADT": displayType = "Adult"
                case "CHD": displayType = "Child"
                case "INF": displayType = "Infant"
                default: displayType = "Passenger"
                }

                let fullName = "\(p.firstName) \(p.lastName)"
                    .trimmingCharacters(in: .whitespaces)

                return PassengerLabelItem(
                    title: "\(displayType) \(index)",
                    fullName: fullName.isEmpty ? nil : fullName,
                    type: type
                )
            }
        }

        // CASE 2: fallback (HomeVM)
        var list: [PassengerLabelItem] = []

        if homeVM.adults > 0 {
            for i in 1...homeVM.adults {
                list.append(PassengerLabelItem(
                    title: "Adult \(i)",
                    fullName: nil,
                    type: "ADT"
                ))
            }
        }

        if homeVM.children > 0 {
            for i in 1...homeVM.children {
                list.append(PassengerLabelItem(
                    title: "Child \(i)",
                    fullName: nil,
                    type: "CHD"
                ))
            }
        }

        if homeVM.infants > 0 {
            for i in 1...homeVM.infants {
                list.append(PassengerLabelItem(
                    title: "Infant \(i)",
                    fullName: nil,
                    type: "INF"
                ))
            }
        }

        return list
    }

    private struct PassengerLabelItem: Hashable {
        let id = UUID()
        let title: String        // "Adult 1"
        let fullName: String?    // nil nếu chưa có data
        let type: String         // ADT / CHD / INF
    }
   
}
