


import SwiftUI

struct AirlinesFilterView: View {
    @EnvironmentObject var vm: SelectFlightViewModel
    @Environment(\.modelContext) private var ctx
    @Binding var isPresented: Bool

    var body: some View {
        FilterSheetContainer(
            isPresented: $isPresented,
            title: "Airlines",

            leftActionTitle: "Select all",
            onLeftAction: {
                vm.selectedAirlines = Set(vm.airlinesOptions.map { $0.id })
            },

            rightActionTitle: "Clear all",
            onRightAction: {
                vm.selectedAirlines.removeAll()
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
                ForEach(vm.airlinesOptions) { opt in
                    CheckboxRowView(
                        label: opt.label,
                        rightLabel: opt.rightLabel,
                        isChecked: vm.selectedAirlines.contains(opt.id)
                    ) {
                        if vm.selectedAirlines.contains(opt.id) {
                            vm.selectedAirlines.remove(opt.id)
                        } else {
                            vm.selectedAirlines.insert(opt.id)
                        }
                    }
                }
            }
        }
    }
}
