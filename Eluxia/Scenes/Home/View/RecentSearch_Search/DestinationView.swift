

// MARK: - RECENT ITEM VIEW (giữ nguyên theo UI cũ)
struct RecentSearchItem: View {
    let fromCode: String
    let fromCity: String
    let toCode: String
    let toCity: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image("history")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)

                Text("\(fromCity) (\(fromCode)) => \(toCity) (\(toCode))")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#0F1330"))

                Spacer()
            }
            .frame(height: 36)
            .padding(.horizontal, 12)
        }
        .buttonStyle(HighlightButtonStyle())
        .contentShape(Rectangle())
    }
}
//
// MARK: - HIGHLIGHT STYLE (bấm highlight hồng nhạt)
struct HighlightButtonStyle: ButtonStyle {
    
    var enabled: Bool = true
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(hex: "#EBF0F7"))
                    .opacity((enabled && configuration.isPressed) ? 1 : 0)
            )
    }
}


import SwiftUI
import SDWebImageSwiftUI

struct DestinationView: View {
    @Binding var isPresented: Bool
    @Binding var selectedCode: String
    @Binding var selectedCity: String
    var isSelectingFrom: Bool
    var title: String
    var onSelectRecent: ((String, String, String, String) -> Void)?

    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool   // 👈 giữ focus, tránh mất bàn phím

    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var airportVM: AirportSearchViewModel
    @State private var selectedIndex: Int? = nil
    @StateObject private var keyboard = KeyboardObserver()

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - HEADER
            HStack {
                Spacer()
                Text(title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color(hex: "#0F1330"))
                    .multilineTextAlignment(.center)
                Spacer()
                Button("Cancel") {
                    isSearchFocused = false
                    isPresented = false
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color(hex: "#345091"))
                .padding(.trailing, 8)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .padding(.top, 20)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {

                    // MARK: - SEARCH + RESULTS trong 1 card trắng (1 TextField duy nhất)
                    VStack(spacing: 0) {
                        // 🔍 Search bar – icon ở TRƯỚC placeholder
                        HStack(spacing: 8) {
                            ZStack(alignment: .leading) {
                                // Icon search bên trái
                                Image("search_d")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 16, height: 16)
                                    .foregroundColor(Color(hex: "#A1A1AA"))
                                    .padding(.leading, 8)

                                // TextField có padding trái để tránh đè icon
                                TextField(
                                    "Search city or airport",
                                    text: $searchText
                                )
                                .font(.system(size: 14))
                                .foregroundColor(.black)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                                .keyboardType(.default)
                                .focused($isSearchFocused)
                                .tint(Color(hex: "#345091"))
                                .submitLabel(.search)
                                .padding(.leading, 28) // 👈 chừa chỗ cho icon
                            }

                            // nút clear nhanh
                            if !searchText.isEmpty {
                                Button {
                                    searchText = ""
                                    isSearchFocused = true
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(Color(hex: "#A1A1AA"))
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .frame(height: 40)
                        .contentShape(Rectangle())
                        .onTapGesture { isSearchFocused = true }

                        // Divider + RESULTS chỉ hiện khi đang gõ
                        if !searchText.isEmpty {
                            Divider().background(Color(hex: "#F2F3F8"))

                            Group {
                                switch airportVM.state {
                                case .loading:
                                    HStack(spacing: 8) {
                                        ProgressView()
                                        Text("Searching…")
                                            .font(.system(size: 14))
                                            .foregroundColor(Color(hex: "#71717A"))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)

                                default:
                                    if airportVM.airports.isEmpty {
                                        // NO RESULT
                                        VStack(spacing: 16) {
                                            AnimatedImage(name: "alertsearchText.gif")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 220, height: 220)

                                            Text("There are no results for \"\(searchText)\"")
                                                .font(.system(size: 20, weight: .semibold))
                                                .foregroundColor(Color(hex: "#0F1330"))
                                                .multilineTextAlignment(.center)

                                            Text("Try other keywords and check your connection.")
                                                .font(.system(size: 16, weight: .regular))
                                                .foregroundColor(Color(hex: "#0F1330"))
                                                .multilineTextAlignment(.center)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.horizontal, 24)
                                        .padding(.top, 40)
                                        .padding(.bottom, 80)
                                        .frame(minHeight: 360)
                                    } else {
                                        // CÓ KẾT QUẢ
                                        LazyVStack(spacing: 0) {

                                            Text("More cities or airports")
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundColor(Color(hex: "#0F1330"))
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)

                                            ForEach(Array(airportVM.airports.prefix(30).enumerated()), id: \.element.code) { index, ap in

                                                SearchResultItem(
                                                    airportName: ap.airportName,
                                                    airportCode: ap.code,
                                                    cityAndCountry: "\(ap.city ?? ""), \(ap.country ?? "")",
                                                    action: {
                                                        selectedCode = ap.code
                                                        selectedCity = ap.city ?? ""

                                                        let newItem = RecentSearch(
                                                            fromCode: isSelectingFrom ? ap.code : selectedCode,
                                                            fromCity: isSelectingFrom ? (ap.city ?? "") : selectedCity,
                                                            toCode:   isSelectingFrom ? selectedCode : ap.code,
                                                            toCity:   isSelectingFrom ? selectedCity : (ap.city ?? "")
                                                        )

                                                        homeVM.addHistoryUI(newItem)
                                                        isPresented = false
                                                        isSearchFocused = false
                                                    },
                                                    pressHighlightEnabled: false
                                                )

                                                .background(
                                                    RoundedRectangle(cornerRadius: 6)
                                                        .fill(index == 0 ? Color(hex: "#EBF0F7") : .clear)
                                                )
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 4)
                                            }
                                        }
                                        .transaction { $0.animation = nil }
                                        .padding(.vertical, 6)
                                    }
                                }
                            }
                            .padding(.bottom, 4)
                            
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(8)
                    .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)
                    .padding(.horizontal, 16)
                    .padding(.top, 0)

                    // MARK: - RECENT
                    if searchText.isEmpty, !homeVM.recentHistory.isEmpty {
                        VStack(spacing: 0) {
                            HStack {
                                Text("Recent search")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(hex: "#0F1330"))
                                Spacer()
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)

                            Divider()

                            VStack(spacing: 0) {
                                ForEach(Array(homeVM.recentHistory.enumerated()), id: \.element.id) { index, item in
                                    RecentSearchItem(
                                        fromCode: item.fromCode,
                                        fromCity: item.fromCity,
                                        toCode: item.toCode,
                                        toCity: item.toCity
                                    ) {
                                        onSelectRecent?(item.fromCode, item.fromCity, item.toCode, item.toCity)
                                        isPresented = false
                                        isSearchFocused = false
                                    }
                                    .background(
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(index == 0 ? Color(hex: "#EBF0F7") : .clear)
                                    )
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                        .background(Color.white)
                       
                        .cornerRadius(8)
                        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    }
                }
                .padding(.top, 8)
            }
            .scrollDismissesKeyboard(.never)
        }
        .keyboardDismissOnTapBackground()
        .background(
            Color(hex: "#ECF4FB")
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture {
                    // 👈 TAP ra ngoài bất kỳ chỗ trống nào để ẩn bàn phím
                    isSearchFocused = false
                }
        )
        .cornerRadius(16, corners: [.topLeft, .topRight])
        .onAppear {
            Task { await homeVM.loadFlightSearchHistory(limit: 3) }
            airportVM.reset()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                isSearchFocused = true
            }
        }
        .onChange(of: isPresented) { _, shown in
            if shown {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    isSearchFocused = true
                }
            }
        }

        
        .onChange(of: searchText) { newValue in
                   if !isSearchFocused { isSearchFocused = true }
                   airportVM.onSearchTextChanged(newValue) // 🟢 FIX ở đây
               }
        
        .onChange(of: airportVM.airports) { _, results in
            selectedIndex = results.isEmpty ? nil : 0
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isSearchFocused = false }
            }
        }
    }
}
