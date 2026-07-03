//
//  AreaCodePickerView.swift
//

import SwiftUI

struct AreaCodePickerView: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel

    // Dùng state riêng cho ô search cho gọn – không phụ thuộc VM
    @State private var searchText: String = ""

    private var filteredCodes: [AreaCode] {
        let all = passengerVM.areaCodes
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return all }
        return all.filter {
            $0.country.localizedCaseInsensitiveContains(searchText) ||
            $0.code.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // ===== Header =====
            HStack {
                Button {
                    // chỉ đóng picker này thôi
                    passengerVM.activeSheet = .none
                } label: {
                    Image("cancel_x")
                        .resizable()
                        .frame(width: 16, height: 16)
                }

                Spacer()

                Text("Area code")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(hex: "#0F1330"))

                Spacer()
                Spacer().frame(width: 16) // cân với icon bên trái
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            // ===== Search bar =====
            HStack(spacing: 8) {
                TextField("Search country or code", text: $searchText)
                    .font(.system(size: 14))
                    .padding(.leading, 12)

                Spacer()

                Image("search_d")
                    .resizable()
                    .frame(width: 16, height: 16)
                    .padding(.trailing, 12)
            }
            .frame(height: 50)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(12)
            .padding(.top, 12)
            .padding(.horizontal, 20)

            // ===== List =====
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(filteredCodes, id: \.code) { item in
                        Button {
                            // Lưu lựa chọn + đóng picker
                            passengerVM.model.phoneCode = item.code
                            passengerVM.selectedAreaCode = item
                            passengerVM.activeSheet = .none
                        } label: {
                            HStack(spacing: 12) {
                                Image(item.flag)
                                    .resizable()
                                    .frame(width: 16, height: 16)

                                Text("\(item.country) (\(item.code))")
                                    .foregroundColor(Color(hex: "#0F1330"))
                                    .font(.system(size: 14))

                                Spacer()
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 20)
                        }

                        Rectangle()
                            .fill(Color(hex: "#F4F4F5"))
                            .frame(height: 1)
                            .padding(.leading, 48)
                    }

                    // Trường hợp rỗng cho đẹp
                    if filteredCodes.isEmpty {
                        Text("No results")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#71717A"))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 16)
                    }
                }
            }
            .padding(.top, 8)
        }
        .background(Color(hex: "#ECF4FB"))
    }
}

