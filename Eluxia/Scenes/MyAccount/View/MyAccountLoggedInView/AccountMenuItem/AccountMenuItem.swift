//
//  AccountMenuItem.swift
//  Eluxia
//
//  Created by admin on 28/12/25.
//

import SwiftUI

struct AccountMenuItem: View {

    let icon: String
    let title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(icon)
                    .resizable()
                    .frame(width:24, height: 24)
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.black)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(14)
            // ✅ SHADOW ĐẸP
                       .shadow(
                           color: Color.black.opacity(0.2),
                           radius: 12,
                           x: 10,
                           y: 10
                       )
        }
    }
}
