import SwiftUI
import SDWebImageSwiftUI
import SDWebImageSVGCoder // nếu dùng SVG

enum TripLeg { case depart, `return` }

struct ExtraBaggageView: View {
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

    // State nội bộ:
    @State private var selectedLegIndex: Int = 0      // 0 = Depart, 1 = Return
    @State private var selectedPaxKey: String? = nil
    @State private var includedKg: Int = 0          // tạm 20kg
    @State private var extraKg: Int = 0
    @State private var confirmedSelections: [String: String?] = [:]

    private func key(_ leg: TripLeg, _ pax: String?) -> String {
        let legKey = (leg == .depart) ? "depart" : "return"
        return "\(legKey)|\(pax ?? "")"
    }

    private let H: CGFloat = 16
    // Convenience:
    private var currentLeg: TripLeg { selectedLegIndex == 0 ? .depart : .return }

    private func closeSheet() {
           if let onClose { onClose() }        // ưu tiên callback truyền vào
           else { vm.activeSheet = .none }     // fallback: tự set về .none
       }
    
    // Helper: đọc/ghi id đang chọn từ VM (theo leg+pax)

    
    private func selectedServiceIdForCurrent() -> String? {
        guard let paxKey = selectedPaxKey else { return nil }
        return vm.getBaggageSelection(for: currentLeg, paxKey: paxKey)
    }
    
      private func setSelectedServiceIdForCurrent(_ id: String?) {
          vm.setBaggageSelection(for: currentLeg, paxKey: selectedPaxKey, serviceId: id)
      }

    private var isLoading: Bool {
        if case .loading = vm.extraServiceState { return true }
        return false
    }

    
    var body: some View {
        VStack(spacing: 0) {
            header

            if isRoundTrip {
                SegmentedTabs(titles: ["Depart", "Return"], selectedIndex: $selectedLegIndex)
                    .padding(.horizontal, H)
                    .padding(.top, 8)
                    .disabled(isLoading)
                
                    .onChange(of: selectedLegIndex) { newIndex, _ in
                        let leg = selectedLegIndexToLeg(newIndex)
                        print("LEG:",leg)
                       
                       print("DATA:", vm.baggageServicesByLeg)

                        includedKg = vm.includedBaggageByLeg[leg] ?? 0
                        syncExtraKgFromSelection(for: leg)
                    }
                
            }
            
            if case .error(let msg) = vm.extraServiceState {
     
                Color.clear
                .frame(height: 1)

           }
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {

                    // Route + logo
                    routeRow
                        .padding(.horizontal, H)

                    // Passenger chips
                    if isCurrentLegSupported {

                        passengerChips
                            .padding(.horizontal, H)

                        HStack(spacing: 4) {
                            Text("Included (Free):")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "#71717A"))

                            Text(
                                vm.includedBaggageTextByLeg[currentLeg]
                                ?? "\(includedKg) kg"
                            )
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#1E293B"))
                        }
                        .padding(.horizontal, H)

                        noExtraBaggageButton

                        baggageList

                    } else {

                        baggageNotSupportedView
                            .padding(.horizontal, H)

                    }
                    
                }
                .padding(.top, 12)
            }

            bottomBar

        }
        .background(Color(hex: "#ECF4FB").ignoresSafeArea())

        .onAppear {
            
            // check hien thị sự lựa chon khi bấm confirm
               if confirmedSelections.isEmpty {
                   for leg in [TripLeg.depart, TripLeg.return] {
                       let paxList = paxChips()

                       for pax in paxList {
                          // let k = "\(leg)|\(pax.slotKey)"
                           let k = key(leg, pax.slotKey)
                           let vmValue = vm.getBaggageSelection(for: leg, paxKey: pax.slotKey)
                           confirmedSelections[k] = vmValue
                       }
                   }
               }
            
            //
           
            if selectedPaxKey == nil {

                   // lấy danh sách pax chip
                   let chips = paxChips()

                   // chọn pax đầu tiên
                   selectedPaxKey = chips.first?.slotKey
               }


            includedKg = vm.includedBaggageByLeg[currentLeg] ?? 0

            if let k = selectedPaxKey,
               vm.getBaggageSelection(for: currentLeg, paxKey: k) == nil {
                vm.setBaggageSelection(for: currentLeg, paxKey: k, serviceId: nil)
            }

            syncExtraKgFromSelection()
        }
        

        .onChange(of: vm.extraServiceState) { newState, _ in
            // chỉ khi hết loading & không lỗi & mảng rỗng
            guard case .success = newState else { return }

        }
        .overlay {
            if isLoading {
                FullscreenLoadingView(message: "Fetching baggage...", subtitle: "")
                    .ignoresSafeArea()     // thêm này cho chắc trên iOS cũ
                    .zIndex(9999)
            }
        }
        // đảm bảo trên mọi lớp
        .allowsHitTesting(!isLoading)
    }
    
    private var baggageNotSupportedView: some View {
        HStack(spacing: 8) {

            Image("error")
                .resizable()
                .frame(width: 16, height: 16)

            Text("Baggage selection isn't suported for this flight")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "#CA8A04"))

            Spacer()
        }
    }
    
    private var noExtraBaggageButton: some View {
        Button {
            setSelectedServiceIdForCurrent(nil)
            extraKg = 0
           // confirmedSelections[key()] = nil
           // confirmedSelections[key(currentLeg, selectedPaxKey)] = nil
        } label: {
            HStack {
                Text("No extra baggage")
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
        .padding(.horizontal, H)
    }
    
    private var baggageList: some View {
        VStack(spacing: 10) {

            if isLoading {

                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white)
                        .frame(height: 56)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                        )
                        .redacted(reason: .placeholder)
                }

            } else {
                ForEach(vm.baggageServicesByLeg[currentLeg] ?? [], id: \.id) { svc in
                    baggageItem(svc)
                }

            }
        }
        .padding(.horizontal, H)
    }
    
    
    private func selectedLegIndexToLeg(_ index: Int) -> TripLeg {
        index == 0 ? .depart : .return
    }

    private func syncExtraKgFromSelection(for leg: TripLeg) {
        guard let paxKey = selectedPaxKey,
              let id = vm.getBaggageSelection(for: leg, paxKey: paxKey),
              let svc = vm.baggageServicesByLeg[leg]?.first(where: { $0.id == id })
        else {
            extraKg = 0
            return
        }
        extraKg = svc.parsedKg
    }
    
    // MARK: Header
    private var header: some View {
        HStack {
            Button(action: {
                rollbackSelections()
                closeSheet() }) {
                Image("cancel_x")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .padding(10)
            }
            Spacer()
            Text("Extra baggage")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: "#1E293B"))
            Spacer()
            Color.clear.frame(width: 36, height: 36)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }
    
    @ViewBuilder
    private func AirlineLogoView(_ source: String, size: CGSize = .init(width: 40, height: 40)) -> some View {
        if let url = URL(string: source), source.lowercased().hasPrefix("http") {
            // URL logo
            WebImage(url: url)
                .resizable()
                .scaledToFit()
                .frame(width: size.width, height: size.height)

        } else {
            // Asset name
            Image(source.isEmpty ? "vietnam_airlines_logo" : source)
                .resizable()
                .scaledToFit()
                .frame(width: size.width, height: size.height)
           
        }
    }

    // MARK: Route row
    private var routeRow: some View {
        HStack(spacing: 12) {

            HStack(spacing: 12) {
                AirlineLogoView(logoNameForCurrentLeg(), size: .init(width: 40, height: 40))
            }
            HStack() {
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
    
    
    private var isCurrentLegSupported: Bool {
        switch currentLeg {
        case .depart:
            return vm.departHasBaggage
        case .return:
            return vm.returnHasBaggage
        }
    }
    
    private func rollbackSelections() {
        for (k, value) in confirmedSelections {

            let parts = k.split(separator: "|")
            guard parts.count == 2 else { continue }

            let leg: TripLeg = parts[0] == "depart" ? .depart : .return
            let pax = String(parts[1])

            // ⚠️ IMPORTANT FIX:
            // value == nil => phải hiểu là "No extra baggage"
            vm.setBaggageSelection(
                for: leg,
                paxKey: pax,
                serviceId: value   // nil = No selection (OK)
            )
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

    // MARK: Passenger chips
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
                                message: "Extra baggage isn't supported for Infant",
                                isError: true
                            )
                            return
                        }
                        selectedPaxKey = pax.slotKey
                        if vm.getBaggageSelection(for: currentLeg, paxKey: selectedPaxKey) == nil {
                            vm.setBaggageSelection(for: currentLeg, paxKey: selectedPaxKey, serviceId: nil)
                        }
                        syncExtraKgFromSelection()
                    } label: {
                        Text(pax.display)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#1E293B"))
                            .padding(.horizontal, 12)
                            .frame(height: 48)
                            .background(selectedPaxKey == pax.slotKey ? Color(hex: "#FFF5F7") : .white)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: "#D1D5DB"), lineWidth: 1))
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

    private func baggageItem(_ svc: ExtraService) -> some View {
        Button {
            setSelectedServiceIdForCurrent(svc.id)
            extraKg = svc.parsedKg
            print("SELECTED MEAL: \(svc.serviceName)")
        } label: {

            HStack(alignment: .top, spacing: 12) {

                // LEFT TEXT
                VStack(alignment: .leading, spacing: 4) {
                    Text(svc.serviceName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#0F1330"))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true) // ✅ cho phép xuống dòng
                }

                Spacer()

                // PRICE
                Text(svc.priceText())
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color(hex: "#0E2633"))
                    .lineLimit(1)

                // RADIO
                RadioCircle(isOn: selectedServiceIdForCurrent() == svc.id)
            }
            .padding(.vertical, 14)   // ✅ padding top bottom thay cho height cố định
            .padding(.horizontal, 12)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
            )
            .cornerRadius(12)
        }
    }

    // MARK: Bottom bar

    // Safe-bottom helper
    private func safeBottomInset() -> CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.bottom ?? 0
    }

    private var bottomBar: some View {
        let total = vm.totalBaggageAmountAllLegs()
            
        return HStack(spacing: 12) {
            // ---- LEFT: Total (không nền trắng riêng) ----
         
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
                // rollback về confirmed
                rollbackSelections()
                closeSheet()
            } label: {
                Text("Cancel")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#3A6BB2"))
                    .frame(width: 86, height: 40)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                    )
                    .cornerRadius(12)
            }

            // ---- RIGHT: Confirm ----

            Button {
                
                //check chon update sanoshot lưa chon
                confirmedSelections.removeAll()

                   for leg in [TripLeg.depart, TripLeg.return] {
                       let paxList = paxChips()

                       for pax in paxList {
                         //  let k = "\(leg)|\(pax.slotKey)"
                           let k = key(leg, pax.slotKey)
                           let vmValue = vm.getBaggageSelection(for: leg, paxKey: pax.slotKey)
                           confirmedSelections[k] = vmValue
                       }
                   }
                //
                guard let paxKey = selectedPaxKey else { return }

                if paxKey.starts(with: "infant") {
                    toastManager.show(
                        type: .error,
                        title: "Not supported",
                        message: "Extra baggage isn't supported for Infant",
                        isError: true
                    )
                    return // ngăn confirm
                }

                // Pax bình thường → logic cũ
                let legTotal = vm.totalBaggageAmountForLeg(currentLeg)
                vm.setBaggageConfirmTotal(amount: legTotal.amount, code: legTotal.code)
                vm.lastBaggageSelectedCount = vm.baggageSelectedCount(for: currentLeg)
             
                Task { @MainActor in
                    await vm.recalcAndPostPriceDetails(source: .baggage)
                }

                closeSheet()
            } label: {
                Text("Confirm")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 86, height: 40)
                    .background(Color(hex: "#3A6BB2"))
                    .cornerRadius(12)
            }
            
            .padding(.trailing,8)
        }
               // padding nội bộ cho content
        .frame(height: 84)                // chiều cao thanh trắng
        .background(Color.white)          // nền trắng cho toàn bộ nhóm
        .cornerRadius(16)                 // bo góc thanh trắng
        .shadow(color: Color.black.opacity(0.10), radius: 10, x: 0, y: 4) // shadow cho thanh
        .padding(.horizontal, H)  
         // khoảng cách với mép màn hình
        .padding(.bottom, max(8, safeBottomInset() + 8)) // đẩy lên khỏi mép dưới + safe area
    }


    // MARK: Helpers
    private func syncExtraKgFromSelection() {
        guard let id = selectedServiceIdForCurrent(),
              let svc = vm.baggageServicesByLeg[currentLeg]?.first(where: { $0.id == id }) else {
            extraKg = 0
            return
        }
        extraKg = svc.parsedKg
    }

}

// MARK: - Small helpers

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

 struct RadioCircle: View {
    let isOn: Bool
    var body: some View {
        ZStack {
            Circle().stroke(Color(hex: "#D1D5DB"), lineWidth: 2).frame(width: 20, height: 20)
            if isOn { Circle().fill(Color(hex: "#345091")).frame(width: 12, height: 12) }
        }
    }
}

struct SegmentedTabs: View {
    let titles: [String]
    @Binding var selectedIndex: Int

    var body: some View {
        ZStack {
            // 🔹 Thanh chung
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "#EBEDF4"), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.12),
                        radius: 6, x: 0, y: 3)

            HStack(spacing: 6) {
                ForEach(titles.indices, id: \.self) { i in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedIndex = i
                        }
                    } label: {
                        ZStack {
                            // 🔸 Nền tab đang chọn (lọt lòng)
                            if selectedIndex == i {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color(hex: "#EBEDF4"))
                                    .padding(2)
                                    .shadow(color: Color.black.opacity(0.08),
                                            radius: 3, x: 0, y: 1)
                            }

                            Text(titles[i])
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(
                                    selectedIndex == i
                                    ? Color(hex: "#345091")
                                    : Color(hex: "#7A85B9")
                                )
                                .lineLimit(1)
                                .minimumScaleFactor(0.9)
                                .padding(.horizontal, 8)
                        }
                        // 🔹 Tab chia đều – không phình
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
        }
        .frame(height: 52)
    }
}









