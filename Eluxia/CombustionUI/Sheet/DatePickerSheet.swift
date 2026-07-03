


import SwiftUI

struct DatePickerSheet: View {
    enum Mode { case dob, expiry }

    let title: String
    var initial: Date?
    let done: (Date) -> Void
    let cancel: () -> Void

    // cấu hình phạm vi năm
    let mode: Mode
    let overrideMinYear: Int?
    let overrideMaxYear: Int?

    // ✅ NEW – giới hạn ngày cụ thể (ưu tiên hơn overrideMinYear/MaxYear)
    let minDate: Date?
    let maxDate: Date?

    @State private var day: Int = 1
    @State private var month: Int = 1
    @State private var year: Int = 1990

    private let monthsShort = Calendar.current.shortMonthSymbols
    private let wheelHeight: CGFloat = 160
    private let corner: CGFloat = 12

   // private var calendar: Calendar { Calendar.current }
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }

    // MARK: - Year range (dựa vào minDate/maxDate nếu có)
    private var currentYear: Int {
        calendar.component(.year, from: Date())
    }

    private var minYear: Int {
        if let minDate {
            return calendar.component(.year, from: minDate)
        }
        if let y = overrideMinYear { return y }
        switch mode {
        case .dob:    return currentYear - 120
        case .expiry: return currentYear
        }
    }

    private var maxYear: Int {
        if let maxDate {
            return calendar.component(.year, from: maxDate)
        }
        if let y = overrideMaxYear { return y }
        switch mode {
        case .dob:    return currentYear
        case .expiry: return currentYear + 30
        }
    }

    private var years: [Int] {
        guard minYear <= maxYear else { return [currentYear] }
        return Array(minYear...maxYear)
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))
                .padding(.top, 8)

            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    // Day
                    Picker("Day", selection: $day) {
                        ForEach(1...daysInMonth(year: year, month: month), id: \.self) { d in
                            Text("\(d)")
                                .font(.system(size: 16))
                                .tag(d)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity,
                           minHeight: wheelHeight,
                           maxHeight: wheelHeight)
                    .clipped()

                    Rectangle().fill(Color(hex: "#F4F4F5"))
                        .frame(width: 1, height: wheelHeight)

                    // Month
                    Picker("Month", selection: $month) {
                        ForEach(1...12, id: \.self) { m in
                            Text(monthsShort[m - 1])
                                .font(.system(size: 16))
                                .tag(m)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity,
                           minHeight: wheelHeight,
                           maxHeight: wheelHeight)
                    .clipped()

                    Rectangle().fill(Color(hex: "#F4F4F5"))
                        .frame(width: 1, height: wheelHeight)

                    // Year
                    Picker("Year", selection: $year) {
                        ForEach(years, id: \.self) { y in
                            Text(String(y))
                                .font(.system(size: 16))
                                .tag(y)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity,
                           minHeight: wheelHeight,
                           maxHeight: wheelHeight)
                    .clipped()
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
            }
            .background(Color.white)
            .cornerRadius(corner)
            .overlay(
                RoundedRectangle(cornerRadius: corner)
                    .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
            )
            .padding(.horizontal, 20)
            .padding(.top, 16)

            Button {
                clampToAllowedRange()
                if let date = dateFromComponents(d: day, m: month, y: year) {
                    done(date)
                } else {
                    cancel()
                }
            } label: {
                Text("Done")
                    .foregroundColor(.white)
                    .font(.system(size: 16, weight: .semibold))
                    .frame(height: 50)
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: "#345091"))
                    .cornerRadius(12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 30)
        }
        .onAppear {
            let base = clampedInitial()
            let comps = calendar.dateComponents([.day, .month, .year], from: base)
            self.day = comps.day ?? 1
            self.month = comps.month ?? 1
            let initYear = comps.year ?? currentYear
            self.year = min(max(initYear, minYear), maxYear)
            clampDayIfNeeded()
            clampToAllowedRange()
        }
        .onChange(of: month) { _ in
            clampDayIfNeeded()
            clampToAllowedRange()
        }
        .onChange(of: year) { _ in
            clampDayIfNeeded()
            clampToAllowedRange()
        }
        .onChange(of: day) { _ in
            clampToAllowedRange()
        }
    }

    // MARK: - Helpers

    private func clampedInitial() -> Date {
        let base: Date = initial ?? defaultInitial()

        if let minDate, base < minDate { return minDate }
        if let maxDate, base > maxDate { return maxDate }
        return base
    }

//    private func defaultInitial() -> Date {
//        switch mode {
//        case .dob:
//            var comps = DateComponents()
//            comps.day = 1
//            comps.month = 1
//            comps.year = min(max(currentYear - 25, minYear), maxYear)
//            return calendar.date(from: comps) ?? Date()
//        case .expiry:
//            return Date()
//        }
//    }
    
    
    private func defaultInitial() -> Date {
        switch mode {
        case .dob:
            var comps = DateComponents()
            comps.day = 1
            comps.month = 1
            comps.year = min(max(currentYear - 25, minYear), maxYear)
            return calendar.date(from: comps) ?? Date()
        case .expiry:
            // ✅ Nếu có minDate (VD: departure + 6 tháng) thì ưu tiên
            if let minDate {
                return minDate
            }
            return Date()
        }
    }


    private func daysInMonth(year: Int, month: Int) -> Int {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        guard let date = calendar.date(from: comps),
              let range = calendar.range(of: .day, in: .month, for: date) else {
            return 31
        }
        return range.count
    }

    private func clampDayIfNeeded() {
        let maxDay = daysInMonth(year: year, month: month)
        if day > maxDay { day = maxDay }
        if day < 1 { day = 1 }
    }

//    private func dateFromComponents(
//        d: Int,
//        m: Int,
//        y: Int
//    ) -> Date? {
//
//        var comps = DateComponents()
//
//        comps.calendar = calendar
//
//       // comps.timeZone = TimeZone(secondsFromGMT: 0)
//
//        comps.day = d
//
//        comps.month = m
//
//        comps.year = y
//
//        return calendar.date(from: comps)
//    }
    private func dateFromComponents(
        d: Int,
        m: Int,
        y: Int
    ) -> Date? {

        var comps = DateComponents()

        comps.calendar = calendar

        comps.timeZone = TimeZone(secondsFromGMT: 0)!

        comps.year = y
        comps.month = m
        comps.day = d

        return calendar.date(from: comps)
    }
    

    // ✅ Clamp date vào [minDate, maxDate]
    private func clampToAllowedRange() {
        guard let date = dateFromComponents(d: day, m: month, y: year) else { return }

        if let minDate, date < minDate {
            apply(date: minDate)
        } else if let maxDate, date > maxDate {
            apply(date: maxDate)
        }
    }

    private func apply(date: Date) {
        let comps = calendar.dateComponents([.day, .month, .year], from: date)
        self.day = comps.day ?? self.day
        self.month = comps.month ?? self.month
        self.year = comps.year ?? self.year
    }
}

extension Calendar {
    func addDays(_ days: Int, to date: Date) -> Date {
        self.date(byAdding: .day, value: days, to: date)!
    }
}


