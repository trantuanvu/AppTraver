

import SwiftUI


struct AddOnsSection: View {
    @EnvironmentObject var vm: PassengerInfoViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add-ons")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(hex: "#0F1330"))
               // .padding(.horizontal, 16)

            VStack(spacing: 12) {
                ForEach($vm.addOns) { $item in // Use Binding here directly
                    let cfg = config(for: item.title)
                    
                    AddOnCardView(
                        item: $item,  // Ensure that the Binding is passed here
                        summaryText: cfg.summaryText,
                        countText: cfg.countText,
                        onChoose: cfg.onChoose
                       
                    )
                    .environmentObject(vm)
                }
            }
           // .padding(.horizontal, 16)
        }
    }
}


// MARK: - Private helpers
private extension AddOnsSection {

    struct AddOnConfig {
        let summaryText: String?
        let countText: String?
        let onChoose: () -> Void
    }

    // Chuyển "" -> nil để AddOnCardView show subtitle mặc định
    func emptyToNil(_ s: String?) -> String? {
        guard let s = s?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty else { return nil }
        return s
    }

    func config(for title: String) -> AddOnConfig {
        switch title {
        // ===================== MEAL =====================
   
        case "Meal":
            let summary = emptyToNil(vm.mealConfirmTotalFormatted())
           
            // dùng snapshot đã Confirm (theo leg hiện tại bạn chốt ở sheet)
          //  let count = vm.lastMealSelectedCount
//            let count =
//                vm.mealSelectedCount(for: .depart)
//              + vm.mealSelectedCount(for: .return)
            
            let count = vm.lastMealSelectedCount
            
            let countText = count > 0 ? "\(count) x Meals selected" : nil

            return AddOnConfig(
                summaryText: summary,
                countText: countText
            ) {
                
              //  vm.activeSheet = .mealSelection
                if let id = vm.bookingId, !id.isEmpty {
//await vm.ensureExtrasAndOpen(type: "Meal")
                    Task { @MainActor in
                        await vm.ensureExtrasAndOpen(type: "Meal", leg: .depart){
                                       // ✅ chỉ mở sheet sau khi đảm bảo extras đã load
                                       
                                   }
                        vm.activeSheet = .mealSelection
                               }
                }
                else {
                           // fallback nếu chưa có bookingId
                           vm.activeSheet = .mealSelection
                       }
            }
            
        // =================== BAGGAGE ====================

        case "Baggage":
            
            let  summary = emptyToNil(vm.baggageConfirmTotalFormatted())
            let count = vm.lastBaggageSelectedCount
           
            let countText = count > 0 ? "\(count) x Baggages selected" : nil

            return AddOnConfig(
                summaryText: summary,
                countText: countText
            ) {
           
                if let id = vm.bookingId, !id.isEmpty {
                    Task { @MainActor in
                        
                        await vm.ensureExtrasAndOpen(type: "Baggage", leg: .depart) {
                                  
                        }
                        vm.activeSheet = .extraBaggage
                    }
                }
                else {
                            vm.activeSheet = .extraBaggage
                        }
            }


        // ====================== SEAT ====================
        case "Seat":
            return AddOnConfig(
                summaryText: nil,
                countText: nil
            ) {
                vm.showSeatSelectionSheet = true
            }

        // ==================== DEFAULT ===================
        default:
            return AddOnConfig(
                summaryText: nil,
                countText: nil
            ) { }
        }
    }
}





