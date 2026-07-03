//
//  TimeFilterView.swift
//  Eluxia
//
//  Created by admin on 18/4/26.
//


import SwiftUI
import SwiftData


struct TimeFilterView: View {
    @EnvironmentObject var vm: SelectFlightViewModel
    @Binding var isPresented: Bool
    
    @EnvironmentObject var homeVM: HomeViewModel
    @Environment(\.modelContext) private var ctx
    
    // MARK: - Mode
     private var mode: FlightSessionMode {

         guard homeVM.tripType == .roundTrip else {
             return .depart
         }

         return homeVM.selectedSegmentIndex == 1
         ? .return
         : .depart
     }

    var body: some View {
        FilterSheetContainer(
            isPresented: $isPresented,
            title: "Flying time",
            onReset: {
                vm.selectedDepartureTimeIDs.removeAll()
                vm.selectedArrivalTimeIDs.removeAll()
                
                Task {

                                   let seg = (homeVM.tripType == .roundTrip)
                                   ? homeVM.selectedSegmentIndex
                                   : nil

                                   await vm.applyLocalQuery(
                                       ctx: ctx,
                                       sessionId: homeVM.currentSessionId,
                                       mode: mode,
                                       segmentIndex: seg
                                   )
                               }
            },
            onDone: {
                
                Task {

                                    let seg = (homeVM.tripType == .roundTrip)
                                    ? homeVM.selectedSegmentIndex
                                    : nil

                                    await vm.applyLocalQuery(
                                        ctx: ctx,
                                        sessionId: homeVM.currentSessionId,
                                        mode: mode,
                                        segmentIndex: seg
                                    )
                                }
              
            }
        ) {
            VStack(spacing: 20) {

                VStack(alignment: .leading) {
                    Text("Departure")
                    TimeOptionGrid(
                        options: vm.departureTimes,
                        selectedIDs: $vm.selectedDepartureTimeIDs
                    )
                }

             
                                    VStack(alignment: .leading, spacing: 8) {

                                        Text("Arrival")

                                        TimeOptionGrid(
                                            options: vm.arrivalTimes,
                                            selectedIDs: $vm.selectedArrivalTimeIDs
                                        )
                    }
           
            }
        }
        
    }
}
