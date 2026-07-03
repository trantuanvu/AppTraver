//
//  KCheckbox.swift
//  Eluxia
//
//  Created by admin on 4/12/25.
//



// KCheckbox.swift

import SwiftUI

struct KCheckbox: View {
    var isOn: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 3)
                    .stroke(Color(hex: "#7A85B9"), lineWidth: 1)
                    .background(
                        RoundedRectangle(cornerRadius: 3)
                            .fill(isOn ? Color(hex: "#345091") : Color.white)
                    )
                    .frame(width: 16, height: 16)

                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                    .opacity(isOn ? 1 : 0)
            }
        }
        .buttonStyle(.plain)
    }
}
