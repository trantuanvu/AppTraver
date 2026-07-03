

import SwiftUI
import SwiftData

struct BudgetFilterView: View {
    @EnvironmentObject var vm: SelectFlightViewModel
    @Environment(\.modelContext) private var ctx
    @EnvironmentObject var homeVM: HomeViewModel
    @Binding var isPresented: Bool

    @State private var localMin: Double = 0
    @State private var localMax: Double = 0

    var body: some View {
        FilterSheetContainer(
            isPresented: $isPresented,
            title: "Budget",
            onReset: {
                localMin = vm.defaultBudgetMin
                localMax = vm.defaultBudgetMax
            },
            onDone: {
            
                vm.budgetMin = localMin
                vm.budgetMax = localMax
                
                Task {
                        let mode: FlightSessionMode =
                            (homeVM.tripType == .roundTrip && homeVM.selectedSegmentIndex == 1)
                            ? .return : .depart

                        vm.activeMode = mode

                        let seg = (homeVM.tripType == .roundTrip) ? homeVM.selectedSegmentIndex : nil

                        await vm.applyLocalQuery(
                            ctx: ctx,
                            sessionId: homeVM.currentSessionId,
                            mode: mode,
                            segmentIndex: seg
                        )
                    }
        
            }
        ) {

            VStack(spacing: 14) {

                // MARK: HEADER (FIX spacing + align chuẩn)
                HStack {
                    Text("Your choice")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color(hex: "#0E2633"))

                    Spacer()

                    Text("\(format(localMin)) - \(format(localMax))")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#0E2633"))
                }
                .padding(.horizontal, 6)
                .padding(.top, 4)

                // MARK: SLIDER BLOCK (GROUPED PROPERLY)
                VStack(spacing: 8) {

                    DoubleSliderView(
                        minValue: $localMin,
                        maxValue: $localMax,
                        range: vm.budgetLowerBound...vm.budgetUpperBound,
                        step: 1,
                        minLabel: "",
                        maxLabel: "",
                        activeColor: Color(hex: "#345091")
                    )
                   
                   // .frame(height: 60)
                    .frame(height: 50)

                    // MARK: RANGE LABEL (ATTACHED TO SLIDER)
                    HStack {
                        Text(format(vm.budgetLowerBound))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(hex: "#0E2633"))

                        Spacer()

                        Text(format(vm.budgetUpperBound))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(hex: "#0E2633"))
                    }
                    .padding(.horizontal, 6)
                    .padding(.top, -4) // 🔥 sát slider hơn nhưng không phá layout
                }
                .padding(.horizontal, 6)

                // MARK: INPUTS (FIX spacing đồng bộ)
                HStack {
                    MinMaxInputView(title: "Min", value: $localMin)

                    Spacer()

                    MinMaxInputView(title: "Max", value: $localMax)
                }
                .padding(.horizontal, 6)
                .padding(.top, 4)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 6) // 🔥 FIX: toàn bộ content padding đều 6
        }
        .onAppear {
            localMin = vm.budgetMin
            localMax = vm.budgetMax
        }
       
    }

    private func format(_ v: Double) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.minimumFractionDigits = 2
        nf.maximumFractionDigits = 2
        return "$\(nf.string(from: NSNumber(value: v)) ?? "\(v)")"
    }
    
}
