



import SwiftUI
import SwiftData

struct FilterView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var vm: SelectFlightViewModel
    
    // ⬇️ thêm 2 dòng này
    @Environment(\.modelContext) private var ctx
    @EnvironmentObject var homeVM: HomeViewModel
 
  
    @State private var durationMinLocal: Double = 0
    @State private var durationMaxLocal: Double = 0

    @State private var budgetMinLocal: Double = 0
    @State private var budgetMaxLocal: Double = 0
  
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Nền mờ (bắt tap)
            Color.black.opacity(0.75)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation { isPresented = false }
                }

            // Sheet (nằm bottom)
            VStack(spacing: 12) {
                // Drag handle
                Capsule()
                    .fill(Color(hex: "#3F95DB"))
                    .frame(width: 100, height: 5)
                    .cornerRadius(2.5)
                    .padding(.top, 8)

                // Title + Reset
                ZStack {
                    Text("Filter")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))

                    HStack {
                        Spacer()

                        if vm.selectedFilterCount(for: vm.activeMode) > 0 {
                            Button(action: {
                                vm.resetAll(for: vm.activeMode)
                                vm.resetFilters(for: vm.activeMode)
                                
                                durationMinLocal = vm.durationMin
                                durationMaxLocal = vm.durationMax
                                budgetMinLocal = vm.budgetMin
                                budgetMaxLocal = vm.budgetMax
                                
                                Task {
                                    let seg = (homeVM.tripType == .roundTrip) ? homeVM.selectedSegmentIndex : nil
                                   // let seg: Int? = (vm.activeMode == .return) ? 1 : 0
                                    //
                                    let sessionId = (vm.activeMode == .depart)
                                        ? vm.departSessionId
                                        : vm.returnSessionId
                                    
                                    await vm.applyLocalQuery(
                                        ctx: ctx,
                                        sessionId: sessionId, mode:vm.activeMode,
                                        segmentIndex: seg
                                    )
                                }
                            }) {
                                Text("Reset")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color(hex: "#345091"))
                            }
                            .transition(.opacity)
                        }
                    }
                    .padding(.horizontal, 16)
                    .animation(.easeInOut, value: vm.selectedFilterCount(for: vm.activeMode))

                }

                Divider()

                // Nội dung filter (giữ nguyên logic của bạn)
                ScrollView {
                    VStack(spacing: 12) {
                        // -- Stops --
                        if !homeVM.directFlightsOnly {
                            SectionCard {
                                SectionHeaderView(
                                    title: "Stops",
                                    isExpanded: $vm.isStopsExpanded
                                )

                                if vm.isStopsExpanded {

                                    VStack(spacing: 8) {

                                        ForEach(vm.stopsOptions) { opt in

                                            CheckboxRowView(
                                                label: opt.label,
                                                rightLabel: opt.rightLabel,
                                                isChecked: vm.selectedStops.contains(opt.id)
                                            ) {
                                                toggleSelectionSet(&vm.selectedStops, id: opt.id)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 8)
                                    .padding(.bottom, 8)
                                }
                            }
                        }

                        // -- Airlines --
                        SectionCard {
                            SectionHeaderView(title: "Airlines", isExpanded: $vm.isAirlinesExpanded)
                            if vm.isAirlinesExpanded {
                                VStack(spacing: 8) {
                                    ForEach(vm.airlinesOptions) { opt in
                                        CheckboxRowView(
                                            label: opt.label,
                                            rightLabel: opt.rightLabel,
                                            isChecked: vm.selectedAirlines.contains(opt.id)
                                        ) { toggleSelectionSet(&vm.selectedAirlines, id: opt.id) }
                                    }
                                }
                                .padding(.horizontal, 8)
                                .padding(.bottom, 8)
                            }
                        }


                        // -- Flying time --
                        SectionCard {
                            SectionHeaderView(
                                title: "Flying time",
                                isExpanded: $vm.isFlyingTimeExpanded
                            )

                            if vm.isFlyingTimeExpanded {

                                VStack(spacing: 12) {

                                    // DEPART
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(vm.activeMode == .depart ? "Departure" : "Return departure")
                                        //Text(mode == .depart ? "Departure" : "Return departure")
                                            .font(.system(size: 16, weight: .semibold))

                                        TimeOptionGrid(
                                            options: vm.departureTimes,
                                            selectedIDs: $vm.selectedDepartureTimeIDs
                                        )
                                    }

                                    // RETURN MODE mới show arrival
                                   // if mode == .return {

                                        VStack(alignment: .leading, spacing: 8) {

                                            Text("Arrival")
                                                .font(.system(size: 16, weight: .semibold))

                                            TimeOptionGrid(
                                                options: vm.arrivalTimes,
                                                selectedIDs: $vm.selectedArrivalTimeIDs
                                            )
                                        }
                                   // }
                                }
                                .padding(.bottom, 8)
                            }
                        }
//   SectionHeaderView(title: "Duration", rightText: "\(Int(durationMinLocal))h - \(Int(durationMaxLocal))h"
                        // -- Duration --
                        SectionCard {
                            SectionHeaderView(
                                title: "Duration",
                                rightText: formatDurationRange(
                                    min: durationMinLocal,
                                    max: durationMaxLocal
                                ), isExpanded: $vm.isDurationExpanded)
                            if vm.isDurationExpanded {

                                DoubleSliderView(
                                    minValue: $durationMinLocal,
                                    maxValue: $durationMaxLocal,
                                    range: vm.durationLowerBound...vm.durationUpperBound,
                                    step: 1.0 / 6.0,
                                    minLabel: String(format: "%.0fh", vm.durationLowerBound),
                                    maxLabel: String(format: "%.0fh", vm.durationUpperBound),
                                    activeColor: Color(hex: "#345091")
                                )
                                
                                .frame(height: 60)
                                .padding(.bottom, 8)
                                .padding(.horizontal, 6)

                            }
                        }

                        // -- Budget --
                        SectionCard {
                            SectionHeaderView(title: "Budget", rightText: formatCurrency(budgetMinLocal) + " - " + formatCurrency(budgetMaxLocal), isExpanded: $vm.isBudgetExpanded)
                            if vm.isBudgetExpanded {
                                VStack(spacing: 12) {

                                    DoubleSliderView(
                                        minValue: $budgetMinLocal,
                                        maxValue: $budgetMaxLocal,
                                        range: vm.budgetLowerBound...vm.budgetUpperBound,
                                        step: 1,
                                        minLabel: formatCurrency(vm.budgetLowerBound),
                                        maxLabel: formatCurrency(vm.budgetUpperBound),
                                        activeColor: Color(hex: "#345091")
                                    )
                                    .frame(height: 60)
                                    .padding(.horizontal, 6)


                                    HStack(spacing: 12) {
                                        MinMaxInputView(title: "Min", value: $budgetMinLocal)
                                        MinMaxInputView(title: "Max", value: $budgetMaxLocal)
                                    }
                                
                                }
                                .padding(.bottom, 8)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .padding(.top, 8)
                    .padding(.bottom, 8)
                }

                // DONE
                Button {
                    
                    // ✅ commit local → VM
                       vm.durationMin = durationMinLocal
                       vm.durationMax = durationMaxLocal

                       vm.budgetMin = budgetMinLocal
                       vm.budgetMax = budgetMaxLocal
                    
                    
                    Task {
                     //   vm.syncUIToCurrentFilterState()
                       // let seg = (vm.activeMode == .return) ? homeVM.selectedSegmentIndex : nil
                        let seg = (vm.activeMode == .return) ? 1 : 0
                        print("SEG:",seg)
                        let sessionId = (vm.activeMode == .depart)
                            ? vm.departSessionId
                            : vm.returnSessionId
                        //homeVM.currentSessionId
                        await vm.applyLocalQuery(ctx: ctx, sessionId: sessionId, mode: vm.activeMode, segmentIndex: seg)
                        
                        }
                    
                    withAnimation { isPresented = false }
                } label: {
                    Text("Done")
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .semibold))
                        .frame(height: 50)
                        .frame(maxWidth: 360)
                        .background(Color(hex: "#3A6BB2"))
                        .cornerRadius(12)
                }
                .padding(.horizontal, 6)
                .padding(.bottom, 30)
            }
            .id(vm.activeMode)
            .frame(maxWidth: .infinity)
            .background(Color(hex: "#ECF4FB"))
            .cornerRadius(28, corners: [.topLeft, .topRight])
            .shadow(radius: 10)
            .frame(maxHeight: UIScreen.main.bounds.height * 0.90)
            .padding(.horizontal, 8)
        }
        .onChange(of: vm.activeMode) { _, _ in
            syncLocalFromVM()
        }

        .onAppear {
          
        
            // ✅ FIX: luôn sync từ VM (KHÔNG dùng lowerBound)
           
            syncLocalFromVM()
          
            print("MODE SHEET FILTER:",vm.activeMode)
            print("TripType:",homeVM.tripType)
            
        }
        .ignoresSafeArea(edges: .bottom)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.easeInOut, value: isPresented)
    }
    
    private func syncLocalFromVM() {
        durationMinLocal = vm.durationMin
        durationMaxLocal = vm.durationMax

        budgetMinLocal = vm.budgetMin
        budgetMaxLocal = vm.budgetMax
    }
    
    private func formatHourMinute(_ value: Double) -> String {

        let totalMinutes = Int(value * 60)

        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        if minutes == 0 {
            return "\(hours)h"
        }

        return "\(hours)h \(minutes)m"
    }

//    private func formatDurationRange(min: Double, max: Double) -> String {
//        "\(formatHourMinute(min)) - \(formatHourMinute(max))"
//    }
    
    private func formatDurationRange(min: Double, max: Double) -> String {
        "\(Int(floor(min)))h - \(Int(ceil(max)))h"
    }

    private func toggleSelectionSet(_ set: inout Set<String>, id: String) {
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
    }
    
    private func currencySymbol(for code: String) -> String {
        switch code.uppercased() {
        case "USD": return "$"
        case "VND": return "đ"
        case "EUR": return "€"
        case "JPY": return "¥"
        default:    return "$" // fallback
        }
    }

    // Nếu bạn đã lưu code tiền tệ trong VM (ví dụ vm.filterCurrencyCode), thay "USD" bằng biến đó.
    private func budgetMinLabel() -> String {
        let sym = currencySymbol(for: "USD")
      //  return String(format: "%@%.0f", sym, vm.budgetLowerBound)
        return formatCurrency(vm.budgetMin)
    }

    private func budgetMaxLabel() -> String {
        let sym = currencySymbol(for: "USD")
       // return String(format: "%@%.0f", sym, vm.budgetUpperBound)
        return formatCurrency(vm.budgetMax)
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.minimumFractionDigits = 2
        nf.maximumFractionDigits = 2
        nf.groupingSeparator = ","
        nf.locale = Locale(identifier: "en_US")
        return "\(currencySymbol(for: "USD"))\(nf.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value))"
    }

}
