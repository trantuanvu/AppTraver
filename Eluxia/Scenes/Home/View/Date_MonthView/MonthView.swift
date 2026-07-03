

import SwiftUI

// MARK: - MonthView
struct MonthView: View {
    let monthDate: Date
    @Binding var departDate: Date
    @Binding var arriveDate: Date?
    @Binding var selectedTab: DatePickerBottomSheetView.Tab
    let showTwoSegments: Bool
    @Binding var isPresented: Bool
    let allowPastDates: Bool

    private let calendar = Calendar.current
    private let columns = 7
    private let columnSpacing: CGFloat = 6
    private let cellHeight: CGFloat = 32
    private let sidePadding: CGFloat = 16

    @GestureState private var dragDate: Date? = nil

    var body: some View {
        VStack(spacing: 8) {
            VStack(spacing: 8) {
                Text(monthTitle(monthDate))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#0F1330"))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)
                    .padding(.horizontal, sidePadding)

                // Weekday headers
                HStack(spacing: columnSpacing) {
                    ForEach(["Su","Mo","Tu","We","Th","Fr","Sa"], id: \.self) { day in
                        Text(day)
                            .font(.system(size: 12))
                            .foregroundColor(Color(hex: "#71717A"))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, sidePadding)
                .padding(.top, 8)

                // Weeks
                let weeks = makeWeeks(for: monthDate)
                VStack(spacing: columnSpacing) {
                    ForEach(0..<weeks.count, id: \.self) { weekIndex in
                        weekRow(weekDates: weeks[weekIndex])
                    }
                }
                .padding(.horizontal, sidePadding)
                .padding(.vertical, 8)
            }
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.03), radius: 4, x: 0, y: 2)
        }
       // .frame(width: 382)
        .frame(maxWidth: .infinity) 
    }

    private func weekRow(weekDates: [Date?]) -> some View {
        GeometryReader { geo in
            let cellWidth = (geo.size.width - CGFloat(columns - 1) * columnSpacing) / CGFloat(columns)
            ZStack(alignment: .leading) {
                // Range highlight
                if let arrive = arriveDate {
                    let start = departDate
                    let validIndices = weekDates.enumerated().compactMap { idx, d -> Int? in
                        guard let d = d else { return nil }
                        return (d >= start && d <= arrive) ? idx : nil
                    }
                    if let first = validIndices.first, let last = validIndices.last {
                        let width = CGFloat(last - first + 1) * (cellWidth + columnSpacing) - columnSpacing
                        let offset = CGFloat(first) * (cellWidth + columnSpacing)
                        Rectangle()
                            .fill(Color(hex: "#EEF0F5"))
                            .frame(width: width, height: cellHeight)
                            .cornerRadius(6)
                            .offset(x: offset)
                    }
                }

                HStack(spacing: columnSpacing) {
                    ForEach(0..<weekDates.count, id: \.self) { i in
                        if let date = weekDates[i] {
                            dayCell(date: date, cellWidth: cellWidth,allowPastDates: allowPastDates)
                        } else {
                            Color.clear.frame(width: cellWidth, height: cellHeight)
                        }
                    }
                }
            }
        }
        .frame(height: cellHeight)
    }

    private func dayCell(date: Date, cellWidth: CGFloat,allowPastDates: Bool) -> some View {
        let isPast = date < Calendar.current.startOfDay(for: Date())
        let isDepart = calendar.isDate(date, inSameDayAs: departDate)
        let isArrive = arriveDate != nil && calendar.isDate(date, inSameDayAs: arriveDate!)
        let isToday = calendar.isDateInToday(date)
      

        let inRange: Bool = {
            if let arrive = arriveDate {
                return date >= departDate && date <= arrive
            }
            return false
        }()

        let disablePast = !allowPastDates && isPast
        
        let tapAction = {
            guard !disablePast else { return }
            if showTwoSegments {
                switch selectedTab {
                case .depart:
                    departDate = date
                    // Lần chọn đầu tiên reset arriveDate
                    arriveDate = nil
                    selectedTab = .arrive
                case .arrive:
                    if date >= departDate {
                        arriveDate = date
                        isPresented = false
                    } else {
                        // Nếu date < departDate → bắt đầu lại như Depart logic
                        departDate = date
                        arriveDate = nil
                        selectedTab = .arrive
                    }
                }
            } else {
                departDate = date
                isPresented = false
            }
        }

        return Button(action: tapAction) {
            ZStack {
                if inRange && !isDepart && !isArrive {
                    Rectangle()
                        .fill(Color(hex: "#EEF0F5"))
                        .frame(width: cellWidth, height: cellHeight)
                        .cornerRadius(6)
                }

                if isDepart || isArrive {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(hex: "#56699D"))
                        .frame(width: cellWidth, height: cellHeight)
                }

                if isToday && !isDepart && !isArrive && !isPast {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(hex: "#EBEDF4"))
                        .frame(width: cellWidth, height: cellHeight)
                }

                Text("\(calendar.component(.day, from: date))")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(disablePast ? Color(hex: "#D4D4D8") : (isDepart || isArrive ? .white : Color(hex: "#0F1330")))
            }
            .frame(width: cellWidth, height: cellHeight)
        }
        .disabled(disablePast)
    }

    private func monthTitle(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }

    private func makeWeeks(for month: Date) -> [[Date?]] {
        var weeks: [[Date?]] = []
        guard let range = calendar.range(of: .day, in: .month, for: month),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: month)) else {
            return weeks
        }

        var days: [Date?] = Array(repeating: nil, count: calendar.component(.weekday, from: firstDay) - 1)
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(date)
            }
        }

        while !days.isEmpty {
            let week = Array(days.prefix(7))
            weeks.append(week)
            if days.count >= 7 { days.removeFirst(7) } else { days.removeAll() }
        }
        return weeks
    }
}
