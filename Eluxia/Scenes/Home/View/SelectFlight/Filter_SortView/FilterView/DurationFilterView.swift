


import SwiftUI


struct DurationFilterView: View {
    @EnvironmentObject var vm: SelectFlightViewModel
    @Binding var isPresented: Bool
    @Environment(\.modelContext) private var ctx
    @EnvironmentObject var homeVM: HomeViewModel

    @State private var localMin: Double = 0
    @State private var localMax: Double = 0

    var body: some View {
        FilterSheetContainer(
            isPresented: $isPresented,
            title: "Duration",
            onReset: {
                localMin = vm.defaultDurationMin
                localMax = vm.defaultDurationMax
            },
            onDone: {
             
                
                vm.durationMin = localMin
                vm.durationMax = localMax
                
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
 
                HStack {
                    Text("Your choice")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color(hex: "#0E2633"))

                    Spacer()

                   // Text("\(Int(localMin))h - \(Int(localMax))h")
                    Text("\(Int(floor(localMin)))h - \(Int(ceil(localMax)))h")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#0E2633"))
                }

                DoubleSliderView(
                    minValue: $localMin,
                    maxValue: $localMax,
                    range: vm.durationLowerBound...vm.durationUpperBound,
                    step: 1.0 / 6.0,
                    minLabel: "",
                    maxLabel: "",
                    activeColor: Color(hex: "#345091")
                )
              
               // .frame(height: 56)
                .frame(height: 50)

                HStack {
                   // Text("\(Int(vm.durationLowerBound))h")
                    Text("\(Int(ceil(vm.durationLowerBound)))h")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#0E2633"))

                    Spacer()

                    Text("\(Int(vm.durationUpperBound))h")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#0E2633"))
                }
                Spacer(minLength: 0)
             
            }
            .frame(maxHeight: .infinity, alignment: .top)
           // .padding(.top, 6)
            .padding(.horizontal, 6)
            .padding(.vertical, 6)
        }
       // .padding(.horizontal, 6)
       // .padding(.vertical, 6) 
        .onAppear {
            localMin = vm.durationMin
            localMax = vm.durationMax
        }
        
    }
}
