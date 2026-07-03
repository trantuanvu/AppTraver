
import SwiftUI

// MARK: - DatePickerBottomSheetView
struct DatePickerBottomSheetView: View {
    @Binding var departDate: Date
    @Binding var arriveDate: Date?
    @Binding var isPresented: Bool
    let showTwoSegments: Bool   // true = RoundTrip, false = OneWay
    let initialTab: Tab         // tab mở sheet đầu tiên
    let allowPastDates: Bool    // chỉ ảnh hưởng việc CHỌN ngày past

    @State private var selectedTab: Tab
    enum Tab { case depart, arrive }

    private let calendar = Calendar.current

    // ✅ Range tháng: ví dụ ±10 năm (240 tháng)
    private var monthOffsets: [Int] {
        Array(-20...20)   // 10 năm trước -> 10 năm sau
        // Nếu muốn 20 năm: Array(-240...240)
    }

    init(
        departDate: Binding<Date>,
        arriveDate: Binding<Date?>,
        isPresented: Binding<Bool>,
        showTwoSegments: Bool,
        initialTab: Tab,
        allowPastDates: Bool = false
    ) {
        self._departDate = departDate
        self._arriveDate = arriveDate
        self._isPresented = isPresented
        self.showTwoSegments = showTwoSegments
        self.initialTab = initialTab
        self.allowPastDates = allowPastDates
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
                    .padding(.trailing, 16)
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
            .frame(maxWidth: .infinity)
            .frame(height: 62)
            .buttonStyle(.plain)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
            )

            // Calendar scroll
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(monthOffsets, id: \.self) { offset in
                            if let monthDate = calendar.date(byAdding: .month, value: offset, to: Date()) {
                                MonthView(
                                    monthDate: monthDate,
                                    departDate: $departDate,
                                    arriveDate: $arriveDate,
                                    selectedTab: $selectedTab,
                                    showTwoSegments: showTwoSegments,
                                    isPresented: $isPresented,
                                    allowPastDates: allowPastDates
                                )
                                .id(offset)   // 👈 để scrollTo(offset) được
                            }
                        }
                    }
                    .padding(.bottom, 20)
                }
                .onAppear {
                    // ✅ Vừa mở là nhảy tới tháng hiện tại (offset = 0)
                    DispatchQueue.main.async {
                        proxy.scrollTo(0, anchor: .top)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .background(Color(hex: "#ECF4FB"))
        .scrollIndicators(.hidden)
    }

    // MARK: - Segment Button
    private func segmentButton(
        title: String,
        dateText: String,
        isSelected: Bool,
        isPlaceholder: Bool = false,
        forceLeading: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Group {
                if forceLeading {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#71717A"))
                        Text(dateText)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(isPlaceholder ? Color(hex: "#A1A1AA") : Color(hex: "#0F1330"))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    .padding(.leading, 12)
                } else {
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
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        return formatter.string(from: date)
    }
}
