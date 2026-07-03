//
//  SortView.swift
//  Eluxia
//
//  Created by admin on 15/9/25.
//


import SwiftUI
import SwiftData

struct SortView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var vm: SelectFlightViewModel
    @State private var tempSelected: String = ""
    
    // ⬇️ thêm
       @Environment(\.modelContext) private var ctx
       @EnvironmentObject var homeVM: HomeViewModel
    @State private var mode: FlightSessionMode = .depart
    
    
    var body: some View {
        ZStack {
            // Nền mờ
            Color.black.opacity(0.75)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation { isPresented = false }
                }
            
            VStack {
                Spacer()
                
                VStack(spacing: 0) {
                    // Thanh kéo
                    Capsule()
                        .fill(Color(hex: "#3F95DB"))
                        .frame(width: 100, height: 5)
                        .cornerRadius(2.5)
                        .padding(.top, 8)
                    
                    // Title
                    Text("Sort")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))
                        .padding(.top, 8)
                    
                    // Danh sách option
                    VStack(spacing: 0) {
                        ForEach(vm.sortOptions, id: \.self) { option in
                            HStack {
                                Text(option)
                                    .foregroundColor(Color(hex: "#0F1330"))
                                    .font(.system(size: 14, weight: .medium))
                                
                                Spacer()
                                
                                ZStack {
                                    Circle()
                                        .stroke(Color(hex: "#7A85B9"), lineWidth: 2)
                                        .frame(width: 18, height: 18)
                                    
                                    if tempSelected == option {
                                        Circle()
                                            .fill(Color(hex: "#345091"))
                                            .frame(width: 12, height: 12)
                                    }
                                }
                            }
                            .frame(height: 48)
                            .padding(.horizontal, 20)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation { tempSelected = option }
                            }
                            
                            if option != vm.sortOptions.last {
                                Rectangle()
                                    .fill(Color(hex: "#F4F4F5"))
                                    .frame(height: 1)
                                    .padding(.leading, 20)
                            }
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    
                    // Nút Done
                    Button {
                   
                        
                        vm.selectedSort = tempSelected
                      
                        
                        Task {
                      
                            let seg = (homeVM.tripType == .roundTrip) ? homeVM.selectedSegmentIndex : nil
                            await vm.applyLocalQuery(ctx: ctx, sessionId: mode == .depart
                                                     ? homeVM.currentSessionId
                                                     : homeVM.returnSessionId, mode: mode, segmentIndex: seg)
                            }
                        withAnimation { isPresented = false }
                    } label: {
                        Text("Done")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(hex: "#3A6BB2"))
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 30)
                }
                .frame(maxWidth: .infinity)
                .background(Color(hex: "#ECF4FB"))
                .cornerRadius(28, corners: [.topLeft, .topRight])
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .onAppear {
            // gán giá trị hiện tại khi mở sheet
            tempSelected = vm.selectedSort
            
            if homeVM.tripType == .roundTrip {
                    mode = homeVM.selectedSegmentIndex == 1 ? .return : .depart
                } else {
                    mode = .depart
                }
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.easeInOut, value: isPresented)
    }
}
