////
//import SwiftUI
//
//struct DatePickerBottomSheetView: View {
//    @Binding var departDate: Date
//    @Binding var arriveDate: Date?
//    @Binding var isPresented: Bool
//    let showTwoSegments: Bool   // true = RoundTrip (hiện cả Depart + Arrive), false = OneWay (chỉ hiện Depart)
//    let initialTab: Tab         // tab được chọn ban đầu (Depart hoặc Arrive)
//
//    
//    @State private var selectedTab: Tab
//    enum Tab { case depart, arrive }
//    
//    private let calendar = Calendar.current
//    
//    init(
//           departDate: Binding<Date>,
//           arriveDate: Binding<Date?>,
//           isPresented: Binding<Bool>,
//           showTwoSegments: Bool,
//           initialTab: Tab
//       ) {
//           self._departDate = departDate
//           self._arriveDate = arriveDate
//           self._isPresented = isPresented
//
//           // ✅ gán giá trị cho let property
//           self.showTwoSegments = showTwoSegments
//           self.initialTab = initialTab
//
//           // ✅ khởi tạo State
//           self._selectedTab = State(initialValue: initialTab)
//       }
//    
//    
//    var body: some View {
//        VStack(spacing: 16) {
//            // Header
//            HStack {
//                Spacer()
//                Text("Date")
//                    .font(.system(size: 20, weight: .semibold))
//                    .foregroundColor(Color(hex: "#0F1330"))
//                Spacer()
//                Button("Cancel") {
//                    isPresented = false
//                }
//                .font(.system(size: 12, weight: .medium))
//                .foregroundColor(Color(hex: "#345091"))
//            }
//            
//
//            // Depart / Arrive Segment
//            HStack(spacing: 0) {
//                segmentButton(
//                    title: "Depart",
//                    dateText: formattedDate(departDate),
//                    isSelected: selectedTab == .depart
//                ) {
//                    selectedTab = .depart
//                }
//                
//                if showTwoSegments {
//                    Divider()
//                        .frame(width: 1, height: 62)
//                        .background(Color(hex: "#F2F3F8"))
//                    
//                    segmentButton(
//                        title: "Arrive",
//                        dateText: arriveDate != nil ? formattedDate(arriveDate!) : "Select a date",
//                        isSelected: selectedTab == .arrive,
//                        isPlaceholder: arriveDate == nil
//                    ) {
//                        selectedTab = .arrive
//                    }
//                }
//            }
//            .frame(width: 382, height: 62)
//            .background(Color.white)
//            .clipShape(RoundedRectangle(cornerRadius: 16))
//            .overlay(
//                RoundedRectangle(cornerRadius: 16)
//                    .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
//            )
//
//            
//            // Calendar scroll
//            ScrollView {
//                VStack(spacing: 20) {
//                    ForEach(0..<12, id: \.self) { offset in
//                        let monthDate = calendar.date(byAdding: .month, value: offset, to: Date())!
//                        MonthView(
//                            monthDate: monthDate,
//                            departDate: $departDate,
//                            arriveDate: $arriveDate,
//                            selectedTab: $selectedTab,
//                            showTwoSegments: showTwoSegments,
//                            isPresented: $isPresented
//                        )
//                    }
//                }
//                .padding(.bottom, 20)
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.top, 12)
//        .background(Color(hex: "#F2F3F8"))
//    }
//    
//    // MARK: - Helpers
//    
//    private func segmentButton(title: String, dateText: String, isSelected: Bool, isPlaceholder: Bool = false, action: @escaping () -> Void) -> some View {
//        Button(action: action) {
//            VStack(spacing: 4) {
//                Text(title)
//                    .font(.system(size: 14))
//                    .foregroundColor(Color(hex: "#71717A"))
//                Text(dateText)
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(isPlaceholder ? Color(hex: "#A1A1AA") : Color(hex: "#0F1330"))
//            }
//            .frame(maxWidth: .infinity, maxHeight: .infinity)
//        }
//    }
//    
//    private func formattedDate(_ date: Date) -> String {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "dd MMM yyyy"
//        return formatter.string(from: date)
//    }
//}
//
//
//
//
//

import SwiftUI

// MARK: - DatePickerBottomSheetView
struct DatePickerBottomSheetView: View {
    @Binding var departDate: Date
    @Binding var arriveDate: Date?
    @Binding var isPresented: Bool
    let showTwoSegments: Bool   // true = RoundTrip, false = OneWay
    let initialTab: Tab         // tab mở sheet đầu tiên
    
    @State private var selectedTab: Tab
    enum Tab { case depart, arrive }
    
    private let calendar = Calendar.current
    
    init(
        departDate: Binding<Date>,
        arriveDate: Binding<Date?>,
        isPresented: Binding<Bool>,
        showTwoSegments: Bool,
        initialTab: Tab
    ) {
        self._departDate = departDate
        self._arriveDate = arriveDate
        self._isPresented = isPresented
        self.showTwoSegments = showTwoSegments
        self.initialTab = initialTab
        self._selectedTab = State(initialValue: initialTab)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Spacer()
                Text("Date")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color(hex: "#0F1330"))
                Spacer()
                Button("Cancel") { isPresented = false }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(hex: "#345091"))
            }
            
            // Segment
            HStack(spacing: 0) {
                segmentButton(
                    title: "Depart",
                    dateText: formattedDate(departDate),
                    isSelected: selectedTab == .depart
                ) { selectedTab = .depart }
                
                if showTwoSegments {
                    Divider()
                        .frame(width: 1, height: 62)
                        .background(Color(hex: "#F2F3F8"))
                    
                    segmentButton(
                        title: "Arrive",
                        dateText: arriveDate != nil ? formattedDate(arriveDate!) : "Select a date",
                        isSelected: selectedTab == .arrive,
                        isPlaceholder: arriveDate == nil
                    ) { selectedTab = .arrive }
                }
            }
            .frame(width: 382, height: 62)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "#E5E7EB"), lineWidth: 1))
            
            // Calendar scroll
            ScrollView {
                VStack(spacing: 20) {
                    ForEach(0..<12, id: \.self) { offset in
                        let monthDate = calendar.date(byAdding: .month, value: offset, to: Date())!
                        MonthView(
                            monthDate: monthDate,
                            departDate: $departDate,
                            arriveDate: $arriveDate,
                            selectedTab: $selectedTab,
                            showTwoSegments: showTwoSegments,
                            isPresented: $isPresented
                        )
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .background(Color(hex: "#F2F3F8"))
        .scrollIndicators(.hidden)
    }
    
    private func segmentButton(title: String, dateText: String, isSelected: Bool, isPlaceholder: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#71717A"))
                Text(dateText)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isPlaceholder ? Color(hex: "#A1A1AA") : Color(hex: "#0F1330"))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        return formatter.string(from: date)
    }
}
