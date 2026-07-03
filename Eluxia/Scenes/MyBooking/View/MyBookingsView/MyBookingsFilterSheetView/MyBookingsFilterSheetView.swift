



import SwiftUI

struct MyBookingsFilterSheetView: View {

    @ObservedObject var vm: MyBookingsViewModel
    var onShowDatePicker: (_ isFrom: Bool) -> Void
    @FocusState private var isFocused: Bool
    var onClose: () -> Void

    @State private var isSelectingFromDate = true
    @State private var isShowingDatePicker = false


    var body: some View {
        VStack(spacing: 20) {

            // Drag indicator
            Capsule()
                .fill(Color.gray.opacity(0.4))
                .frame(width: 40, height: 5)
                .padding(.top, 8)

            // Title + Reset
            HStack {
                Text("Filter bookings")
                    .font(.system(size: 22, weight: .semibold))

                Spacer()

                Button("Reset") {
                    vm.keyword = ""
                    vm.fromDate = nil
                    vm.toDate = nil
                }
                .foregroundColor(Color(hex: "#345091"))
            }

       
            // SEARCH FIELD
            HStack(spacing: 8) {

                Image(systemName: "magnifyingglass")
                    .foregroundColor(Color(hex: "#A1A1AA"))

                TextField(
                    "Search by order ID, destination...",
                    text: $vm.keyword
                )
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "#0F1330"))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .keyboardType(.default)
                .submitLabel(.search)
                .focused($isFocused)
                .tint(Color(hex: "#345091")) // 👈 caret màu xanh thấy rõ

                // Clear button
                if !vm.keyword.isEmpty {
                    Button {
                        vm.keyword = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color(hex: "#A1A1AA"))
                    }
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(hex: "#F2F3F8"))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isFocused ? Color(hex: "#345091") : Color.clear, lineWidth: 1)
            )
            .contentShape(Rectangle())
            .onTapGesture {
                isFocused = true
            }
            
        
            // DATE RANGE BUTTON
            Button {
                isFocused = false
                // ✅ Mở DatePicker ngay trên FilterSheet, không đóng FilterSheet
                isSelectingFromDate = true
                isShowingDatePicker = true
                onShowDatePicker(isSelectingFromDate)
            } label: {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.gray)

                    if let from = vm.fromDate, let to = vm.toDate {
                        Text("\(from.formatted(date: .abbreviated, time: .omitted)) - \(to.formatted(date: .abbreviated, time: .omitted))")
                            .foregroundColor(.black)
                    } else if let from = vm.fromDate {
                        Text("\(from.formatted(date: .abbreviated, time: .omitted)) - ?")
                            .foregroundColor(.gray)
                    } else {
                        Text("Pick a date range")
                            .foregroundColor(.gray)
                    }

                    Spacer()
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(14)
            }

            // SEARCH BUTTON
            Button {
                isFocused = false
                // ✅ Gọi API chỉ khi bấm Search
                vm.onTapSearch()
                onClose() // đóng FilterSheet
            } label: {
                HStack {
                    Image(systemName: "magnifyingglass")
                    Text("Search bookings")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(hex: "#345091"))
                .foregroundColor(.white)
                .cornerRadius(16)
            }
           // .disabled(vm.isLoading || vm.fromDate == nil || vm.toDate == nil)
            .disabled(vm.isLoading)

            Spacer()
        }
        .padding(.horizontal, 24)
        .presentationDetents([.medium])
        .presentationDragIndicator(.hidden)
        
        .sheet(isPresented: $isShowingDatePicker) {
            DatePickerBottomSheetView(
                departDate: Binding(
                    get: { vm.fromDate ?? Date() },
                    set: { vm.fromDate = $0 }
                ),
                arriveDate: Binding(
                    get: { vm.toDate ?? Date() },
                    set: { vm.toDate = $0 }
                ),
                isPresented: $isShowingDatePicker,
                showTwoSegments: true,
                initialTab: .depart,
                allowPastDates: true
            )
            .onChange(of: vm.fromDate) { _ in
                autoCloseIfNeeded()
            }
            .onChange(of: vm.toDate) { _ in
                autoCloseIfNeeded()
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                isFocused = true
            }
        }
        
    }
    
    
    private func autoCloseIfNeeded() {
        if vm.fromDate != nil && vm.toDate != nil {
            isShowingDatePicker = false
        }
    }
}

