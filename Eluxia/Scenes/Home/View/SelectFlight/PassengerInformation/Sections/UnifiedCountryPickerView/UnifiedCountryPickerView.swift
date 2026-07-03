//

import SwiftUI

enum CountryPickerKind {
    case areaCode
    case nationality
    case countryOfIssue
}

struct UnifiedCountryPickerView: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel

    // Config
    let kind: CountryPickerKind
    let returnSheet: PassengerSheet?
    let titleOverride: String?

    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool

    // Title
    private var titleText: String {
        if let t = titleOverride { return t }
        switch kind {
        case .areaCode:       return "Area code"
        case .nationality:    return "Nationality"
        case .countryOfIssue: return "Country of issue"
        }
    }

    // Mode hiển thị
    private var showDialCode: Bool { kind == .areaCode }

    // Data sources
    private var areaCodeItems: [AreaCode] {
        // Ưu tiên từ API (map từ countryResults), rỗng thì fallback local
        let api = passengerVM.areaCodesFromAPI
        return api.isEmpty ? passengerVM.areaCodes : api
      //  passengerVM.areaCodes
    }
   // private var countryItems: [Country] { passengerVM.countryResults }

    
    private var countryItems: [Country] {        // FIX
           passengerVM.countryResults
               .filter { !$0.name.contains("_1") }
               // Nếu flag rỗng mà bạn vẫn muốn show thì có thể bỏ filter dưới:
               .filter { ($0.flag ?? "").isEmpty == false }
               .sorted {
                   $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
               }
       }
    

    // Filter cục bộ (mềm mại trong khi chờ API)
    private func filteredAreaCodes() -> [AreaCode] {
        let all = areaCodeItems
        let key = searchText.trimmingCharacters(in: .whitespaces)
        guard !key.isEmpty else { return all }
        return all.filter { $0.country.localizedCaseInsensitiveContains(key) || $0.code.localizedCaseInsensitiveContains(key) }
    }

    // Sau: giữ logic filter nhưng dùng list đã “dọn”
    private func filteredCountries() -> [Country] {
        let all = countryItems
        let key = searchText.trimmingCharacters(in: .whitespaces)
        guard !key.isEmpty else { return all }
        return all.filter { $0.name.localizedCaseInsensitiveContains(key) }
    }

    // Đóng về sheet chỉ định
    private func closePicker() {
        if let ret = returnSheet {
            passengerVM.activeSheet = ret
        } else {
            passengerVM.activeSheet = .none
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // ===== Header =====
            HStack {
                Button { closePicker() } label: {
                    Image("cancel_x").resizable().frame(width: 16, height: 16)
                }
                Spacer()
                Text(titleText)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(hex: "#0F1330"))
                Spacer()
                Spacer().frame(width: 16)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            // ===== Search bar =====
            HStack(spacing: 8) {
                TextField("Search country", text: $searchText)
                    .font(.system(size: 14))
                    .padding(.leading, 12)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .keyboardType(.asciiCapable)
                    .focused($isSearchFocused)                 // 🔧 NEW
                    .tint(Color(hex: "#345091"))               // 🔧 caret màu giống DestinationView
                    .submitLabel(.search)

                // 🔧 Nút clear và ẨN icon search bên phải khi có text
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                        isSearchFocused = true                 // giữ focus sau khi clear
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: "#A1A1AA"))
                    }
                    .padding(.trailing, 8)
                } else {
                    // icon search chỉ hiện khi rỗng
                    Image("search_d")
                        .resizable()
                        .frame(width: 16, height: 16)
                        .padding(.trailing, 12)
                        .foregroundColor(Color(hex: "#A1A1AA"))
                }
            }
            .frame(height: 50)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(12)
            .contentShape(Rectangle())                         // bấm cả vùng để focus
            .onTapGesture { isSearchFocused = true }           // 🔧 NEW
            .padding(.top, 12)
            .padding(.horizontal, 20)
            // Giữ nguyên onChange & onAppear ở dưới

            .onAppear {
                if passengerVM.countryResults.isEmpty {
                    Task { await passengerVM.loadAllCountries(selectDefaultVN: true) }
                }
                // 🔧 auto focus khi mở (mềm mại như DestinationView)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    isSearchFocused = true
                }
            }
            
            // ===== Result box =====
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(Color.white)

                ScrollView {
                    VStack(spacing: 0) {
                        if showDialCode {
                            let items = filteredAreaCodes()
                            // id phải unique: (country|code) – tránh trùng +61 v.v.
                            ForEach(items, id: \.compositeKey) { item in
                                rowAreaCode(item)
                            }
                            if items.isEmpty { emptyState() }
                        } else {
                            let items = filteredCountries()
                            // id an toàn hơn: name|code (UK/GB, RU/RUS…)
                            ForEach(items, id: \.compositeKey) { c in
                                rowCountry(c)
                            }
                            if items.isEmpty { emptyState() }
                        }
                    }
                    .padding(.vertical, 4)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 220)
            .padding(.bottom, 8)
            
            .tint(Color(hex: "#345091"))          // chỉ ảnh hưởng trong picker// NEW
            .buttonStyle(PlainButtonStyle())
        }
    }

    // MARK: - Rows (đã nâng chiều cao & bỏ divider)
    @ViewBuilder
    private func rowAreaCode(_ item: AreaCode) -> some View {
        Button {
            passengerVM.model.phoneCode = item.code
            passengerVM.selectedAreaCode = item
            passengerVM.model.contactCountryCode = item.alpha2
            
        
            closePicker()
        } label: {
            HStack(spacing: 6) {
                FlagView(item.flag)
               // FlagView(item.flag, alpha2: item.alpha2)
                HStack( spacing: 4) {
                    Text(item.country)
                        .foregroundColor(Color(hex: "#0F1330"))
                        .font(.system(size: 14, weight: .medium))
                    Text("(\(item.code))") // ví dụ: +84
                        .foregroundColor(Color(hex: "#71717A"))
                        .font(.system(size: 13))
                }
                Spacer()
            }
            .padding(.vertical, 14)     // ⬅️ cell cao hơn
            .padding(.horizontal, 16)
            .contentShape(Rectangle())
        }
    }
    
    
    @ViewBuilder
    private func rowCountry(_ c: Country) -> some View {
        Button {
            switch kind {
                
                
            case .nationality:
                passengerVM.nationality     = c.name
                passengerVM.nationalityCodeSelected = c.code
                // ⬇️ lưu alpha-2 code
                if let editing = passengerVM.editingSlot, var entry = passengerVM.entry(for: editing) {
                    entry.nationalityCode = c.code
                    entry.applyNationality(from: c)
                    passengerVM.passengers[editing] = entry
                }
            case .countryOfIssue:
                passengerVM.countryOfIssue  = c.name
                passengerVM.issueCountryCodeSelected = c.code   
                if let editing = passengerVM.editingSlot, var entry = passengerVM.entry(for: editing) {
                    entry.countryOfIssueCode = c.code
                    entry.applyIssueCountry(from: c)    
                    passengerVM.passengers[editing] = entry
                }
            case .areaCode:
                break
            }
            closePicker()
        } label: {
            HStack(spacing: 12) {
                FlagView(c.flag)
               // FlagView(c.flag, alpha2: c.code)
                Text(c.name)
                    .foregroundColor(Color(hex: "#0F1330"))
                    .font(.system(size: 14, weight: .medium))
                Spacer()
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .contentShape(Rectangle())
        }
    }

    
    @ViewBuilder
    private func emptyState() -> some View {
        let trimmed = searchText.trimmingCharacters(in: .whitespaces)
        VStack(spacing: 8) {
            if trimmed.count < 2 {
                Text("Type at least 2 characters to search")
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "#71717A"))
            } else {
                Text("No results")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#71717A"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.vertical, 16)
    }

    // MARK: - Flag helpers

    private func isEmojiFlag(_ s: String) -> Bool {
        let scalars = s.unicodeScalars
        guard scalars.count >= 1 else { return false }
        return scalars.allSatisfy { (0x1F1E6...0x1F1FF).contains(Int($0.value)) }
    }

    
}

private extension Country {
    var compositeKey: String { "\(name)|\(code)" }
}






