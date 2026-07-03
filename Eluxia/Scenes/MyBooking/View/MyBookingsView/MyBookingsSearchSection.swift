

import SwiftUI

struct MyBookingsSearchSection: View {
    @EnvironmentObject var vm: MyBookingsViewModel
    @Binding var showDatePicker: Bool
    @FocusState.Binding var isSearchFocused: Bool

    private var hasSelectedDate: Bool {
        vm.fromDate != nil || vm.toDate != nil
    }

    private var dateRangeText: String {
        let df = DateFormatter()
        df.dateFormat = "dd MMM yyyy"

        if let from = vm.fromDate, let to = vm.toDate {
            return "\(df.string(from: from)) - \(df.string(from: to))"
        } else if let from = vm.fromDate {
            return df.string(from: from)
        } else {
            return "Pick a date range"
        }
    }

    var body: some View {
        VStack(spacing: 12) {

            // ================= SEARCH =================
            HStack(spacing: 8) {
                Image(vm.keyword.isEmpty ? "search_mb" : "search_rs")
                    .resizable()
                    .frame(width: 16, height: 16)

                ZStack(alignment: .leading) {

                    // Placeholder KHÔNG ăn touch
                    if vm.keyword.isEmpty {
                        Text("Search by order ID, destination,...")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#A1A1AA"))
                            .allowsHitTesting(false)
                    }

                    TextField("", text: $vm.keyword)
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#1E293B"))
                        .focused($isSearchFocused)
                        .submitLabel(.search)
                        .textFieldStyle(.plain)
                        .tint(Color(hex: "#345091"))
                        .onSubmit {
                            vm.onTapSearch()
                            isSearchFocused = false
                        }
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                    .background(Color.white.cornerRadius(12))
            )

            // ================= DATE =================
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                    .background(Color.white.cornerRadius(12))

                HStack {
                    Image(hasSelectedDate ? "calendar_bk_active" : "calendar_mb")
                        .resizable()
                        .frame(width: 16, height: 16)

                    Text(dateRangeText)
                        .font(.system(size: 14))
                        .foregroundColor(
                            hasSelectedDate
                            ? Color(hex: "#1E293B")
                            : Color(hex: "#A1A1AA")
                        )

                    Spacer()

                    if hasSelectedDate {
                        Button {
                            vm.fromDate = nil
                            vm.toDate = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(Color(hex: "#9CA3AF"))
                        }
                    }
                }
                .padding(.horizontal, 12)
            }
            .frame(height: 50)
            .onTapGesture {
                isSearchFocused = false
                showDatePicker.toggle()
            }
        }
    }
}
