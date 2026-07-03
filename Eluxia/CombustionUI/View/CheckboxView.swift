//
//  CheckboxView.swift
//  Eluxia
//
//  Created by admin on 1/10/25.
//

import SwiftUI


struct CheckboxView: View {
    @Binding var isChecked: Bool
    var title: String

    var body: some View {
        Button {
            isChecked.toggle()
        } label: {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color(hex: "#7A85B9"), lineWidth: 1)
                        .frame(width: 16, height: 16)
                        .background(isChecked ? Color(hex: "#345091") : Color.white)
                        .cornerRadius(4)

                    if isChecked {
                        Image(systemName: "checkmark")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 10, height: 10)
                            .foregroundColor(.white)
                    }
                }

                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))

                Spacer()
            }
        }
    }
}
