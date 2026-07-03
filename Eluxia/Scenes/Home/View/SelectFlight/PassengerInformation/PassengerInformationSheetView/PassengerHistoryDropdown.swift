//
//  PassengerHistoryDropdown.swift
//  Eluxia
//
//  Created by admin on 24/3/26.
//

import SwiftUI

struct PassengerHistoryDropdown: View {
    let items: [PassengerHistoryItem]
    let onSelect: (PassengerHistoryItem) -> Void

    @State private var selectedId: String?

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 4) {

                ForEach(items) { item in
                    Button {
                        selectedId = item.id

                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            onSelect(item)
                        }
                    } label: {
                        HStack {
                            Text(item.fullName)   // ✅ FULL NAME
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
                        ? Color(hex: "#EBF0F7")
                        : Color.clear
                    )
                    .cornerRadius(6)
                }
            }
            .padding(4)
        }
        .frame(maxHeight: 180)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}
