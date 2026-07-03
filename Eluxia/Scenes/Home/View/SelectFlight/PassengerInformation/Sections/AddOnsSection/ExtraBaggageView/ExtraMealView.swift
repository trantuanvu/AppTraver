

import SwiftUI
import SDWebImageSwiftUI


struct ExtraMealView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var vm: PassengerInfoViewModel
    @EnvironmentObject var toastManager: ToastManager
    @EnvironmentObject var homeVM: HomeViewModel
    
    var onClose: (() -> Void)? = nil

    // Input từ ngoài:
    let isRoundTrip: Bool
    let departRoute: (code: String, city: String)
    let returnRoute: (code: String, city: String)?
    let departLogoName: String
    let returnLogoName: String?

    // State:
    @State private var selectedLegIndex: Int = 0          // 0 = Depart, 1 = Return
    @State private var selectedPaxKey: String? = nil      // "adult_1"...
    @State private var confirmedMealSelections: [String: String?] = [:]
    
//    private func key(_ leg: TripLeg, _ pax: String?) -> String {
//        "\(leg == .depart ? "depart" : "return")|\(pax ?? "")"
//    }
   
    private func key(_ leg: TripLeg, _ paxKey: String?) -> String {
        let legKey = (leg == .depart) ? "depart" : "return"
        return "\(legKey)|\(paxKey ?? "")"
    }
 
    private let H: CGFloat = 16

    // Convenience
    private var currentLeg: TripLeg { selectedLegIndex == 0 ? .depart : .return }

    private func closeSheet() {
        if let onClose { onClose() } else { vm.activeSheet = .none }
    }

    private func comboKey(leg: TripLeg, paxKey: String?) -> String {
        let legKey = (leg == .depart) ? "depart" : "return"
        return "\(legKey)|\(paxKey ?? "contact")"
    }

    // ✅ NEW – Single select

    
//    private func selectedServiceIdForCurrent() -> String? {
//        let k = key(currentLeg, selectedPaxKey)
//
//        return vm.getMealSelection(for: currentLeg, paxKey: selectedPaxKey)
//            ?? confirmedMealSelections[k]
//    }
    
    private func selectedServiceIdForCurrent() -> String? {
        guard let paxKey = selectedPaxKey else { return nil }
        return vm.getMealSelection(for: currentLeg, paxKey: paxKey)
    }

//
//    private func setSelectedServiceIdForCurrent(_ id: String?) {
//        vm.setMealSelection(
//            for: currentLeg,
//            paxKey: selectedPaxKey,
//            serviceId: id
//        )
//    }
    
    private func setSelectedServiceIdForCurrent(_ id: String?) {
        guard let paxKey = selectedPaxKey else { return }
        let k = key(currentLeg, paxKey)

        // 🔥 CLEAR trước
        vm.selectedMeals[k] = nil

        // 🔥 SET lại
        vm.selectedMeals[k] = id
    }
    

    private var isMealSupported: Bool {
        switch currentLeg {
        case .depart:
            return vm.departHasMeal
        case .return:
            return vm.returnHasMeal
        }
    }

    private var isLoading: Bool {
         if case .loading = vm.extraServiceState { return true }
         return false
     }
    
    // ✅ Meal not supported inline
    private var mealNotSupportedView: some View {
        HStack(spacing: 8) {
            Image("error")
                .resizable()
                .frame(width: 16, height: 16)

            Text("Meal selection isn't supported for this flight")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "#CA8A04"))

            Spacer()
        }
        .padding(.horizontal, H)
    }
    
    private func selectService(_ svc: ExtraService) {
        setSelectedServiceIdForCurrent(svc.id)
    }
    
       private func totalAmount() -> (amount: Double, code: String) {
           vm.totalMealAmount(for: currentLeg, paxKey: selectedPaxKey)
         
       }

    var body: some View {
        VStack(spacing: 0) {
            header

            if isRoundTrip {
               
                SegmentedTabs(titles: ["Depart", "Return"], selectedIndex: $selectedLegIndex)
                    .padding(.horizontal, H)
                    .padding(.top, 8)
            
            }

            if case .error(let msg) = vm.extraServiceState {
                // show toast + có thể hiển thị inline nếu muốn
                Color.clear
                    .frame(height: 1)
                  
            }

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    // Route + logo
                    routeRow
                        .padding(.horizontal, H)

                    // Passenger chips
                    passengerChips
                        .padding(.horizontal, H)
                    
                    // Hiển thị inline nếu không hỗ trợ meal
                    //  if !(currentLeg == .depart ? vm.departHasMeal : vm.returnHasMeal)
                    if !isMealSupported {
                        mealNotSupportedView
                    } else {
                        // Section title
                        Text("Menu")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#1E293B"))
                            .padding(.horizontal, H)

                        VStack(spacing: 10) {
                            if isLoading {
                                ForEach(0..<4, id: \.self) { _ in
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white)
                                        .frame(height: 76)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                                        )
                                        .redacted(reason: .placeholder)
                                }
                            } else {
                                // No meal option
                                Button {
                                    setSelectedServiceIdForCurrent(nil)
                                   // confirmedMealSelections["\(currentLeg)|\(selectedPaxKey ?? "")"] = nil
                                } label: {
                                    HStack {
                                        Text("No meal")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(Color(hex: "#1E293B"))

                                        Spacer()

                                        RadioCircle(isOn: selectedServiceIdForCurrent() == nil)
                                    }
                                    .frame(height: 52)
                                    .padding(.horizontal, 12)
                                    .background(Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                                    )
                                    .cornerRadius(12)
                                }
// ForEach(vm.extraServices, id: \.id)
                                // Meal items
                                ForEach(vm.mealServicesByLeg[currentLeg] ?? [], id: \.id) { svc in
                                    mealItem(svc)
                                }
                            }
                        }
                        .padding(.horizontal, H)
                        .padding(.bottom, 100)
                    }
                }
                .padding(.top, 12)
            }

            bottomBar
        }
        .background(Color(hex: "#ECF4FB").ignoresSafeArea())
 
      
        
        .onAppear {
            
            confirmedMealSelections.removeAll()

                for leg in [TripLeg.depart, TripLeg.return] {
                    let chips = paxChips()

                    for pax in chips {
                        let k = key(leg, pax.slotKey)
                        let vmValue = vm.getMealSelection(for: leg, paxKey: pax.slotKey)
                        confirmedMealSelections[k] = vmValue
                    }
                }
            
            
            print("IS CHECK ROUND TRIP MEAL:",isRoundTrip)
            if selectedPaxKey == nil {
                selectedPaxKey = paxChips().first?.slotKey
            }

            guard let key = selectedPaxKey else { return }

            if vm.getMealSelection(for: currentLeg, paxKey: key) == nil {
                vm.setMealSelection(for: currentLeg, paxKey: key, serviceId: nil)
            }

            syncMealFromSelection()

            print("ONAPPEAR MEAL:", currentLeg, key)
        }
        
    
        .onChange(of: selectedLegIndex) { _, _ in
            if let key = selectedPaxKey,
               vm.getMealSelection(for: currentLeg, paxKey: key) == nil {
                vm.setMealSelection(for: currentLeg, paxKey: key, serviceId: nil)
            }

            syncMealFromSelection()
        }
        
       
        .overlay(
                   Group {
                       if isLoading {
//                           LoadingOverlay(title: "Fetching meals...")
                           FullscreenLoadingView(message: "Fetching meal...", subtitle: "")
                       }
                   }
               )
    .allowsHitTesting(!isLoading)
        
    }
    

    private func syncMealFromSelection() {
        guard let paxKey = selectedPaxKey,
              let id = vm.getMealSelection(for: currentLeg, paxKey: paxKey),
              let svc = vm.mealServicesByLeg[currentLeg]?.first(where: { $0.id == id })
        else {
            return
        }

        // không cần extra value như baggage, meal chỉ cần state sync nhẹ
        print("SYNC MEAL:", currentLeg, paxKey, id)
    }
    
    private func fetchMealIfSupported(for leg: TripLeg) {
        Task { @MainActor in
            await vm.tryFetchExtraServices(type: "Meal", for: leg)
        }
    }
    

    // MARK: Header
    private var header: some View {
        HStack {
            Button(action: {
                
                rollbackSelections()
                closeSheet()
                
            }) {
                Image("cancel_x")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .padding(10)
            }
            Spacer()
            Text("Meal selection")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: "#1E293B"))
            Spacer()
            Color.clear.frame(width: 36, height: 36)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }
    
    private func rollbackSelections() {
        for (k, value) in confirmedMealSelections {
            let parts = k.split(separator: "|")
            guard parts.count == 2 else { continue }

            let leg: TripLeg = parts[0] == "depart" ? .depart : .return
            let pax = String(parts[1])

            vm.setMealSelection(for: leg, paxKey: pax, serviceId: value)
        }
    }

    // MARK: Route row (same as baggage)
    private var routeRow: some View {
        HStack(spacing: 12) {
            AirlineLogoView(logoNameForCurrentLeg(), size: .init(width: 40, height: 40))

            VStack(alignment: .leading, spacing: 2) {
                Text(routeCodeForCurrentLeg())
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "#1E293B"))
                Text(routeCityForCurrentLeg())
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(Color(hex: "#1E293B"))
            }
            Spacer()
        }
    }

    @ViewBuilder
    private func AirlineLogoView(_ source: String, size: CGSize = .init(width: 40, height: 40)) -> some View {
        if let url = URL(string: source), source.lowercased().hasPrefix("http") {
            WebImage(url: url)
                .resizable()
                .scaledToFit()
                .frame(width: size.width, height: size.height)
        } else {
            Image(source.isEmpty ? "vietnam_airlines_logo" : source)
                .resizable()
                .scaledToFit()
                .frame(width: size.width, height: size.height)
        }
    }

    private func logoNameForCurrentLeg() -> String {
        switch currentLeg {
        case .depart: return departLogoName
        case .return: return returnLogoName ?? "airline_logo_placeholder"
        }
    }
    private func routeCodeForCurrentLeg() -> String {
        switch currentLeg {
        case .depart: return departRoute.code
        case .return: return returnRoute?.code ?? ""
        }
    }
    private func routeCityForCurrentLeg() -> String {
        switch currentLeg {
        case .depart: return departRoute.city
        case .return: return returnRoute?.city ?? ""
        }
    }

    // MARK: Passenger chips (same)
    private var passengerChips: some View {
        let chips = paxChips()
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                
                ForEach(chips, id: \.slotKey) { pax in
                    let isInfant = pax.slotKey.starts(with: "infant")

                    Button {
                        if isInfant {
                            toastManager.show(
                                type: .error,
                                title: "Not supported",
                                message: "Meal isn't supported for Infant",
                                isError: true
                            )
                            return
                        }

                        selectedPaxKey = pax.slotKey
                       
                        // đảm bảo có state cho pax này
                        if vm.getMealSelection(for: currentLeg, paxKey: selectedPaxKey) == nil {
                            vm.setMealSelection(for: currentLeg, paxKey: selectedPaxKey, serviceId: nil)
                        }
                        syncMealFromSelection()
                        
                    } label: {
                        Text(pax.display)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#1E293B"))
                            .padding(.horizontal, 12)
                            .frame(height: 48)
                            .background(
                                selectedPaxKey == pax.slotKey
                                ? Color(hex: "#FFF5F7")
                                : .white
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                            )
                            .cornerRadius(12)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .opacity(isInfant ? 0.6 : 1)
                    }
                }
                
            }
            .padding(.vertical, 4)
        }
    }


    private func paxChips() -> [PaxChip] {
        
        // 🔥 ƯU TIÊN BOOKING FLOW
//           if !vm.passengers.isEmpty {
//               return vm.passengers.values.map { entry in
//                   PaxChip(
//                       slotKey: entry.slotKey,
//                       display: "\(entry.title) \(entry.firstName) \(entry.lastName)"
//                   )
//               }
//           }
        
        if !vm.passengers.isEmpty {
            return vm.passengers.values
                .sorted { lhs, rhs in
                    orderIndex(lhs.slot) < orderIndex(rhs.slot)
                }
                .map { entry in
                    PaxChip(
                        slotKey: entry.slotKey,
                        display: "\(entry.title) \(entry.firstName) \(entry.lastName)"
                    )
                }
        }

        var chips: [PaxChip] = []

        // Adults
        for i in 0..<homeVM.adults {

            let index = i + 1
            let key = "adult_\(index)"
            let slot = PassengerSlot.adult(index)

            if let p = vm.passengers[slot] {

                let name = "\(p.title) \(p.firstName) \(p.lastName)"
                    .trimmingCharacters(in: .whitespaces)

                chips.append(
                    PaxChip(
                        slotKey: key,
                        display: name.isEmpty ? "Adult \(index)" : name
                    )
                )

            } else {

                chips.append(
                    PaxChip(
                        slotKey: key,
                        display: "Adult \(index)"
                    )
                )
            }
        }

        // Children
        for i in 0..<homeVM.children {

            let index = i + 1
            let key = "child_\(index)"
            let slot = PassengerSlot.child(index)

            if let p = vm.passengers[slot] {

                let name = "\(p.title) \(p.firstName) \(p.lastName)"
                    .trimmingCharacters(in: .whitespaces)

                chips.append(
                    PaxChip(
                        slotKey: key,
                        display: name.isEmpty ? "Child \(index)" : name
                    )
                )

            } else {

                chips.append(
                    PaxChip(
                        slotKey: key,
                        display: "Child \(index)"
                    )
                )
            }
        }

        // Infants
        for i in 0..<homeVM.infants {

            let index = i + 1
            let key = "infant_\(index)"
            let slot = PassengerSlot.infant(index)

            if let p = vm.passengers[slot] {

                let name = "\(p.title) \(p.firstName) \(p.lastName)"
                    .trimmingCharacters(in: .whitespaces)

                chips.append(
                    PaxChip(
                        slotKey: key,
                        display: name.isEmpty ? "Infant \(index)" : name
                    )
                )

            } else {

                chips.append(
                    PaxChip(
                        slotKey: key,
                        display: "Infant \(index)"
                    )
                )
            }
        }

        return chips
    }
    

    // MARK: Meal item (dynamic height, left: description + price, right: square checkbox centered)
    private func mealItem(_ svc: ExtraService) -> some View {
        Button {
          //  toggleService(svc)
            selectService(svc)
        } label: {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(svc.serviceName)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(hex: "#1E293B"))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(svc.priceText()) // PriceUtils format ("$4.21")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(hex: "#345091"))
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Checkbox vuông, canh giữa bên phải
//                SquareCheckbox(isOn: selectedIDsForCurrent().contains(svc.id))
                RadioCircle(isOn: selectedServiceIdForCurrent() == svc.id)

                    .frame(width: 24, height: 24, alignment: .center)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
            )
            .cornerRadius(12)
        }
    }

    // MARK: Bottom bar (Total + Cancel + Confirm)
    private var bottomBar: some View {
      //  let total = totalAmount()
      //  let total = vm.totalMealAmountForLeg(currentLeg)
        let total = vm.totalMealAmountAllLegs()
        return HStack(spacing: 12) {
            // ---- LEFT: Total ----
            VStack(alignment: .leading, spacing: 6) {
                Text("Total")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#1E293B"))

                let sym = PriceUtils.symbol(for: total.code)
                HStack(spacing: 4) {
                    Text(sym)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(Color(hex: "#345091"))

                    Text(PriceUtils.formatAmount(total.amount, fractionDigits: 2))
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))
                }
                .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 20)

            // ---- MIDDLE: Cancel ----
            Button {
                // rollback snapshot
//                   for (k, value) in confirmedMealSelections {
//
//                       let parts = k.split(separator: "|")
//                       guard parts.count == 2 else { continue }
//
//                       let leg: TripLeg = parts[0] == "depart" ? .depart : .return
//                       let pax = String(parts[1])
//
//                       vm.setMealSelection(for: leg, paxKey: pax, serviceId: value)
//                   }
                //
                rollbackSelections()
                closeSheet()
            } label: {
                Text("Cancel")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#3A6BB2"))
                    .frame(width: 86, height: 48)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                    )
                    .cornerRadius(12)
            }
 
            Button {
                
                confirmedMealSelections.removeAll()

                    for leg in [TripLeg.depart, TripLeg.return] {
                        let chips = paxChips()

                        for pax in chips {
                            let k = key(leg, pax.slotKey)
                            let vmValue = vm.getMealSelection(for: leg, paxKey: pax.slotKey)
                            confirmedMealSelections[k] = vmValue
                        }
                    }
                
                guard let paxKey = selectedPaxKey else { return }

                if paxKey.starts(with: "infant") {
                    toastManager.show(
                        type: .error,
                        title: "Not supported",
                        message: "Meal isn't supported for Infant",
                        isError: true
                    )
                    return // ngăn confirm
                }

                
                // pax bình thường → logic cũ

                let total = vm.totalMealAmountAllLegs()
                let count = vm.mealSelectedCountAllLegs()
              

                vm.setMealConfirmTotal(amount: total.amount, code: total.code)
                vm.lastMealSelectedCount = count
               
                Task { @MainActor in
                    await vm.recalcAndPostPriceDetails(source: .meal)
                }

                print("TAP MEAL CONFIM")
                closeSheet()
            } label: {
                Text("Confirm")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 86, height: 48)
                    .background(Color(hex: "#3A6BB2"))
                    .cornerRadius(12)
            }
            
            
            .padding(.trailing, 8)
        }
        .frame(height: 84)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.10), radius: 10, x: 0, y: 4)
        .padding(.horizontal, H)
        .padding(.bottom, max(8, safeBottomInset() + 8))
    }

    // Safe-bottom helper
    private func safeBottomInset() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.bottom ?? 0
    }
}

// MARK: - Small helpers (reused)

private struct PaxChip {
    let slotKey: String
    let display: String
}

private func orderIndex(_ slot: PassengerSlot) -> Int {
    switch slot {
    case .adult(let i): return i
    case .child(let i): return 100 + i
    case .infant(let i): return 200 + i
    }
}

private struct SquareCheckbox: View {
    let isOn: Bool
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color(hex: "#D1D5DB"), lineWidth: 2)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isOn ? Color(hex: "#345091") : Color.white)
                )
            if isOn {
                Image(systemName: "checkmark")
                    .foregroundColor(.white)
                    .font(.system(size: 12, weight: .bold))
            }
        }
        .frame(width: 24, height: 24)
        .contentShape(Rectangle())
    }
}

