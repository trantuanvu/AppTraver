

import SwiftUI

struct MyBookingsView: View {

    @StateObject private var vm = MyBookingsViewModel()
    @EnvironmentObject var userSession: UserSession

    @State private var selectedBookingId: String?
    @State private var isShowingCancelSheet = false
    @State private var isShowingFilterSheet = false
    @State private var isShowingDatePicker = false
    @State private var isSelectingFromDate = true
    @State private var didLoad = false

    private let statuses: [BookingStatus] = [
        .processing, .booked, .confirm, .completed, .cancelled
    ]

    var body: some View {
        ZStack {
            Image("mybooking_bk").resizable().scaledToFill().ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: 120)

                Text("My booking")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundColor(Color(hex: "#345091"))
                    .padding(.bottom, 16)

                if !userSession.isLoggedIn {
                    MyBookingsLoginSectionView()
                        .padding(.horizontal, 24)
                        .padding(.bottom, 16)
                }

                MyBookingsStatusSegment(selectedStatus: $vm.selectedStatus)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)

                HStack {
                    Text("Your flight booking")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))
                    Spacer()
                    Button {
                        isShowingFilterSheet = true
                    } label: {
                        HStack(spacing: 6) {
                            Image("filterbooking").resizable().frame(width: 14, height: 14)
                            Text("Filter")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color(hex: "#F59E0B"))
                        }
                        .padding(.vertical, 6)
                        .padding(.horizontal, 8)
                        .background(Color(hex: "#FFF7E0"))
                        .cornerRadius(6)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 12)

                // TabView
                TabView(selection: $vm.selectedStatus) {
                    ForEach(statuses, id: \.self) { status in
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 16) {
                                MyBookingsListSection { bookingId in
                                    selectedBookingId = bookingId
                                    isShowingCancelSheet = true
                                }
                                Spacer(minLength: 100)
                            }
                            .padding(.horizontal, 24)
                            .padding(.top, 8)
                        }
                        .refreshable {
                          
                            // ✅ refresh đúng filter + default nếu chưa chọn
                            Task {  // 🔥 tạo task riêng, tránh bị SwiftUI cancel
                                    await vm.reloadFromPull(status: vm.selectedStatus)
                            }
                            
                        }
                        .tag(status)
                    }
                }
                .onChange(of: vm.selectedStatus) { newValue in
                    vm.applyFilter(status: newValue)          // ✅ tap segment load đúng page 0 + filter
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: vm.selectedStatus)
                .frame(maxWidth: .infinity)
            }

            if let id = selectedBookingId, isShowingCancelSheet {
                CancelBookingView(isPresented: $isShowingCancelSheet, bookingId: id)
                    .zIndex(999)
            }
        }
        .sheet(isPresented: $isShowingFilterSheet) {
            MyBookingsFilterSheetView(
                vm: vm,
                onShowDatePicker: { isFrom in
                    isSelectingFromDate = isFrom
                    isShowingDatePicker = true
                },
                onClose: { isShowingFilterSheet = false }
            )
        }

        
                .onAppear {

                    vm.applyFilter(status: .processing)
                }
        
        .environmentObject(vm)
        .toolbar(.hidden, for: .navigationBar)
    }
}
