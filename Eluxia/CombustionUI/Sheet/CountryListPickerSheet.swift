//
//  CountryListPickerSheet.swift
//  Eluxia
//
//  Created by admin on 29/10/25.
//

import SwiftUI

struct CountryListPickerSheet: View {
    let title: String
    let searchPlaceholder: String
    let options: [String]
    let selected: String
    let onSelect: (String) -> Void
    let cancel: () -> Void

    @State private var query = ""

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button(action: cancel) {
                    Image("cancel_x")
                        .resizable()
                        .frame(width: 16, height: 16)
                }
                Spacer()
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(hex: "#1E293B"))
                Spacer()
                Color.clear.frame(width: 16, height: 16)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)

            // Search
            HStack {
                Image(systemName: "magnifyingglass")
                TextField(searchPlaceholder, text: $query)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
            }
            .padding(.horizontal, 12)
            .frame(height: 44)
            .background(Color(hex: "#F3F4F6"))
            .cornerRadius(10)
            .padding(.horizontal, 20)

            // List
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(filtered, id: \.self) { c in
                        Button(action: { onSelect(c) }) {
                            HStack {
                                Text(c)
                                    .foregroundColor(Color(hex: "#0F1330"))
                                Spacer()
                                if c == selected {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(Color(hex: "#345091"))
                                }
                            }
                            .padding(.vertical, 14)
                            .padding(.horizontal, 20)
                        }
                        Divider()
                            .padding(.leading, 20)
                    }
                }
            }
            .frame(maxHeight: 320)

            Spacer(minLength: 8)
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: -2)
        )
        .padding(.horizontal, 8)
    }

    private var filtered: [String] {
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return options }
        return options.filter { $0.localizedCaseInsensitiveContains(query) }
    }
}
