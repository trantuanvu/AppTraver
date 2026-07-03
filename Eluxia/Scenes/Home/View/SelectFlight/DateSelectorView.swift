



import SwiftUI

struct DateSelectorStyle {
    // Selected
    let selectedGradient: [Color]
    let selectedTextColor: Color
    let selectedShadow: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat)

    // Unselected
    let unselectedFill: Color
    let unselectedBorder: Color
    let unselectedWeekdayColor: Color
    let unselectedDayColor: Color
    let unselectedShadow: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat)

    // Common
    let chipCorner: CGFloat
    let borderWidth: CGFloat

    static let brand = DateSelectorStyle(
        // ✅ Gradient chọn: top → bottom [#B4A4CB, #7A85B9, #345091]
        selectedGradient: [Color(hex: "#3A6BB2"),
                           Color(hex: "#44BFFF")
                          // Color(hex: "#345091")
                          ],
        selectedTextColor: .white,
        selectedShadow: (Color(hex: "#345091").opacity(0.25), 10, 0, 5),

        // ✅ Không chọn: fill #F2F3F8, border #EBEDF4, text #345091
        unselectedFill: Color(hex: "#ECF4FB"),
        unselectedBorder: Color(hex: "#EBF0F7"),
        unselectedWeekdayColor: Color(hex: "#345091"),
        unselectedDayColor: Color(hex: "#345091"),
        unselectedShadow: (Color.black.opacity(0.04), 4, 0, 2),

        chipCorner: 10,
        borderWidth: 1
    )
}


struct DateSelectorView: View {
    let selected: Date
    let minDate: Date
    let maxDate: Date
    var onPick: (Date) -> Void
    var style: DateSelectorStyle = .brand

    private let visibleItems = 4
    private let itemWidth: CGFloat = 55
    private let spacing: CGFloat = 6

    @State private var startIndex: Int = 0   // ✅ chỉ số bắt đầu của “trang” hiện tại (4 ô)

    // Toàn bộ danh sách ngày trong [minDate, maxDate]
    private var dates: [Date] {
        var out: [Date] = []
        let cal = Calendar.current
        var d = cal.startOfDay(for: minDate)
        let maxD = cal.startOfDay(for: maxDate)
        while d <= maxD {
            out.append(d)
            guard let nd = cal.date(byAdding: .day, value: 1, to: d) else { break }
            d = nd
        }
        return out
    }

    // tổng số trang (mỗi trang 4 ngày)
    private var maxPageStart: Int {
        max(0, dates.count - visibleItems)
    }

    var body: some View {
        ScrollViewReader { proxy in
            HStack(spacing: 12) {

                // ◀️ Lùi đúng 1 “trang” (4 ô). Không chọn ngày, chỉ cuộn.
                navButton(image: "date_left") {
                    page(by: -visibleItems, proxy: proxy)
                }
                .disabled(startIndex <= 0)

                // Dải 4 ô cố định chiều rộng — luôn khớp lưới 4
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: spacing) {
                        ForEach(Array(dates.enumerated()), id: \.offset) { idx, date in
                            DateChip(
                                date: date,
                                isSelected: Calendar.current.isDate(date, inSameDayAs: selected),
                                style: style
                            )
                            .frame(width: itemWidth, height: 56)
                            .id(idx) // ✅ scroll theo index để bám lưới
                            .onTapGesture {
                                // chỉ khi user tap mới chọn ngày (=> phía ngoài mới gọi API)
                                withAnimation { onPick(date) }
                            }
                            .opacity(isInRange(date) ? 1.0 : 0.35)
                        }
                    }
                }
                .frame(
                    width: itemWidth * CGFloat(visibleItems) + spacing * CGFloat(visibleItems - 1),
                    height: 64
                )
                // Căn trang ban đầu theo selected (không center, luôn căn lưới 4)
                .onAppear {
                    startIndex = pageStartIndex(for: selected)
                    scrollToStart(proxy: proxy, animated: false)
                }
                // Khi user chọn ngày mới (tap chip), ta đưa “cửa sổ 4 ô” về trang chứa ngày đó
                .onChange(of: selected) { _, newV in
                    startIndex = pageStartIndex(for: newV)
                    scrollToStart(proxy: proxy)
                }

                // ▶️ Tiến đúng 1 “trang” (4 ô). Không chọn ngày, chỉ cuộn.
                navButton(image: "date_right") {
                    page(by: +visibleItems, proxy: proxy)
                }
                .disabled(startIndex >= maxPageStart)
            }
        }
    }

    // MARK: - Helpers

    // trang bắt đầu chứa “date” (căn lưới 4)
    private func pageStartIndex(for date: Date) -> Int {
        guard let idx = dates.firstIndex(where: { Calendar.current.isDate($0, inSameDayAs: date) }) else {
            return 0
        }
        let start = (idx / visibleItems) * visibleItems
        return min(max(0, start), maxPageStart)
    }

    // scroll đến ô đầu trang (căn trái), không đổi selected
    private func scrollToStart(proxy: ScrollViewProxy, animated: Bool = true) {
        guard dates.indices.contains(startIndex) else { return }
        if animated {
            withAnimation { proxy.scrollTo(startIndex, anchor: .leading) }
        } else {
            proxy.scrollTo(startIndex, anchor: .leading)
        }
    }

    // chuyển trang ±4 ô (không chọn ngày)
    private func page(by offset: Int, proxy: ScrollViewProxy) {
        let newStart = min(max(0, startIndex + offset), maxPageStart)
        guard newStart != startIndex else { return }
        startIndex = newStart
        scrollToStart(proxy: proxy)
    }

    private func isInRange(_ d: Date) -> Bool {
        let cal = Calendar.current
        let sd = cal.startOfDay(for: d)
        return sd >= cal.startOfDay(for: minDate) && sd <= cal.startOfDay(for: maxDate)
    }

    private func navButton(image: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .padding(10)
                .background(
                    Circle()
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.08), radius: 3, x: 0, y: 1)
                )
        }
    }
}

// Không đổi – giữ đúng style chip như trước
private struct DateChip: View {
    let date: Date
    let isSelected: Bool
    let style: DateSelectorStyle

    private var weekdayFull: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE"
        return f.string(from: date)
    }

    private var dayMonthText: String {
        let f = DateFormatter()
        f.dateFormat = "dd/MM"
        return f.string(from: date)
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(weekdayFull)
                .font(.system(size: 8, weight: .regular))
                .foregroundColor(isSelected ? style.selectedTextColor
                                             : style.unselectedWeekdayColor)
            Text(dayMonthText)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(isSelected ? style.selectedTextColor
                                             : style.unselectedDayColor)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 6)
        .background(
            ZStack {
                if isSelected {
                    LinearGradient(colors: style.selectedGradient, startPoint: .top, endPoint: .bottom)
                        .clipShape(RoundedRectangle(cornerRadius: style.chipCorner, style: .continuous))
                        .shadow(color: style.selectedShadow.color,
                                radius: style.selectedShadow.radius,
                                x: style.selectedShadow.x, y: style.selectedShadow.y)
                } else {
                    RoundedRectangle(cornerRadius: style.chipCorner, style: .continuous)
                        .fill(style.unselectedFill)
                        .overlay(
                            RoundedRectangle(cornerRadius: style.chipCorner, style: .continuous)
                                .stroke(style.unselectedBorder, lineWidth: style.borderWidth)
                        )
                        .shadow(color: style.unselectedShadow.color,
                                radius: style.unselectedShadow.radius,
                                x: style.unselectedShadow.x, y: style.unselectedShadow.y)
                }
            }
        )
    }
}
