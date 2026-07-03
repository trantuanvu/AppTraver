//
//  PassengerInformationSummaryCard.swift
//  Eluxia
//
//  Created by admin on 30/10/25.
//

import SwiftUI



struct PassengerInformationSummaryCard: View {
    let label: String      // ví dụ "Adult 1"
    let fullName: String   // ví dụ "DO NGOC MINH TAM"
    var onEdit: () -> Void

    var body: some View {
        Button(action: onEdit) {
            HStack(spacing: 12) {
                Image("user_Pi")
                    .resizable()
                    .frame(width: 20, height: 20)
                    .padding(.top, 2) // canh icon vs text

                // “Adult 1: DO NGOC MINH TAM”
                Text("\(label): \(fullName)")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#345091"))
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
//                    .lineLimit(1)
//                    .truncationMode(.tail)

                Spacer(minLength: 8)

                Image("editInfo")
                    .resizable()
                    .frame(width: 20, height: 20)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            //.frame(height: 40)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
    }
}
