



import SwiftUI
import SwiftData

struct StopsFilterView: View {
    @EnvironmentObject var vm: SelectFlightViewModel
    @Environment(\.modelContext) private var ctx
    @Binding var isPresented: Bool

    var body: some View {
        FilterSheetContainer(
            isPresented: $isPresented,
            title: "Stops",
            onReset: {
                vm.selectedStops.removeAll()
                Task {
                    await vm.applyLocalQuery(
                        ctx: ctx,
                        sessionId: vm.currentSessionId,
                        mode: vm.activeMode
                    )
                }

            },
            onDone: {
            
                
                Task {
                    await vm.applyLocalQuery(
                        ctx: ctx,
                        sessionId: vm.currentSessionId,
                        mode: vm.activeMode
                    )
                }
            }
        ) {
            VStack(spacing: 10) {
                ForEach(vm.stopsOptions) { opt in
                    CheckboxRowView(
                        label: opt.label,
                        rightLabel: opt.rightLabel,
                        isChecked: vm.selectedStops.contains(opt.id)
                    ) {
                        if vm.selectedStops.contains(opt.id) {
                            vm.selectedStops.remove(opt.id)
                        } else {
                            vm.selectedStops.insert(opt.id)
                        }
                    }
                }
            }
        }
    }
}
