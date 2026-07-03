



import SwiftData
import SwiftUI

struct FlightFilterBar: View {

    @EnvironmentObject var vm: SelectFlightViewModel
    @EnvironmentObject var homeVM: HomeViewModel
    @Environment(\.modelContext) private var ctx

    let isLoading: Bool

    var body: some View {

        Group {

            if isLoading {

                skeletonBar

            } else {

                filterContent
            }
        }
        .frame(height: 60)
        .background(Color(hex: "#EEF0F5"))
    }
}

// MARK: - REAL CONTENT
private extension FlightFilterBar {

    var filterContent: some View {

        ScrollView(.horizontal, showsIndicators: false) {

            HStack(spacing: 8) {

                FilterIconButton(count: vm.selectedFilterCount(for: vm.activeMode)) {
                    vm.activeSheet = .filter
                }

                if !homeVM.directFlightsOnly {

                    FilterChip(
                        title: "Stops",
                        isActive: !vm.selectedStops.isEmpty,
                        action: {
                            vm.activeSheet = .stops
                        },
                        onClear: {
                            Task {
                                await vm.clearStopsAndReload(ctx: ctx)
                            }
                        }
                    )
                }

                FilterChip(
                    title: "Airlines",
                    isActive: !vm.selectedAirlines.isEmpty,
                    action: {
                        vm.activeSheet = .airlines
                    },
                    onClear: {
                        Task {
                            await vm.clearAirlinesAndReload(ctx: ctx)
                        }
                    }
                )

                FilterChip(
                    title: "Flying time",
                    isActive:  !vm.selectedDepartureTimeIDs.isEmpty ||
                    !vm.selectedArrivalTimeIDs.isEmpty,
                    action: {
                        vm.activeSheet = .time
                    },
                    onClear: {
                        Task {
                            await vm.clearTimeAndReload(ctx: ctx)
                        }
                    }
                )

                FilterChip(
                    title: "Duration",
                    isActive: vm.isDurationChanged,
                    action: {
                        vm.activeSheet = .duration
                    },
                    onClear: {
                        Task {
                            await vm.clearDurationAndReload(ctx: ctx)
                        }
                    }
                )

                FilterChip(
                    title: "Budget",
                    isActive: vm.isBudgetChanged,
                    action: {
                        vm.activeSheet = .budget
                    },
                    onClear: {
                        Task {
                            await vm.clearBudgetAndReload(ctx: ctx)
                        }
                    }
                )
            }
            .padding(.horizontal, 16)
        }
    }
}

// MARK: - SKELETON
private extension FlightFilterBar {

    var skeletonBar: some View {

        ScrollView(.horizontal, showsIndicators: false) {

            HStack(spacing: 8) {

                skeletonFilterIcon

                if !homeVM.directFlightsOnly {
                    skeletonChip(title: "Stops")
                }

                skeletonChip(title: "Airlines")

                skeletonChip(title: "Flying time")

                skeletonChip(title: "Duration")

                skeletonChip(title: "Budget")
            }
            .padding(.horizontal, 16)
        }
        .scrollDisabled(true)
        .allowsHitTesting(false)
    }

    var skeletonFilterIcon: some View {

        RoundedRectangle(cornerRadius: 8)
            .fill(Color.white)
            .frame(width: 40, height: 36)
            .overlay(
                Circle()
                    .fill(Color(hex: "#D8E0EE"))
                    .frame(width: 14, height: 14)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(hex: "#DCE3EF"), lineWidth: 1)
            )
            .shimmering()
    }

    func skeletonChip(title: String) -> some View {

        HStack(spacing: 6) {

            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.clear)

            Circle()
                .fill(Color(hex: "#D8E0EE"))
                .frame(width: 14, height: 14)
        }
        .overlay(alignment: .leading) {

            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: "#D8E0EE"))
                .frame(height: 12)
                .padding(.trailing, 24)
        }
        .padding(.horizontal, 12)
        .frame(height: 36)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(hex: "#DCE3EF"), lineWidth: 1)
        )
        .cornerRadius(8)
        .fixedSize()
        .shimmering()
    }
}

// MARK: - SHIMMER
struct ShimmerModifier: ViewModifier {

    @State private var phase: CGFloat = -1

    func body(content: Content) -> some View {

        content
            .overlay {

                GeometryReader { geo in

                    LinearGradient(
                        colors: [
                            .clear,
                            Color.white.opacity(0.55),
                            .clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .rotationEffect(.degrees(18))
                    .offset(x: geo.size.width * phase)
                }
            }
            .mask(content)
            .onAppear {

                withAnimation(
                    .linear(duration: 1.1)
                    .repeatForever(autoreverses: false)
                ) {
                    phase = 1.5
                }
            }
    }
}

extension View {

    func shimmering() -> some View {
        modifier(ShimmerModifier())
    }
}
