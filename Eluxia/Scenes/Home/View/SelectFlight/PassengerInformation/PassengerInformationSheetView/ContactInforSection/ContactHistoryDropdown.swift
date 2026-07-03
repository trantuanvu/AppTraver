//
//  ContactHistoryDropdown.swift
//  Eluxia
//
//  Created by admin on 23/3/26.
//

import SwiftUI


struct ContactHistoryDropdown: View {
    let items: [ContactHistoryItem]
    let onSelect: (ContactHistoryItem) -> Void

    @State private var selectedId: String?

    var body: some View {
        ScrollView(showsIndicators: false) { // ❌ bỏ indicator
            VStack(spacing: 4) {

                ForEach(items) { item in
                    Button {
                        selectedId = item.id

                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            onSelect(item)
                        }
                    } label: {
                        HStack {
                            Text(item.fullName)
                                .foregroundColor(.black)
                                .font(.system(size: 14))

                            Spacer()
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .background(
                        selectedId == item.id
                        ? Color(hex: "#EBF0F7")   // 🎨 NEW highlight
                        : Color.clear
                    )
                    .cornerRadius(6)
                }
            }
            .padding(4) // 👈 padding trong cho đẹp
        }
        .frame(maxHeight: 180)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(hex: "#D1D5DB"), lineWidth: 1) // border
                )
        )
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}
