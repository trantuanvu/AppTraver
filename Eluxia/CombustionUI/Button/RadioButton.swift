//
//  RadioButton.swift
//  Eluxia
//
//  Created by admin on 1/11/25.
//

import SwiftUI

struct RadioButton: View {
    var isChecked: Bool

    var body: some View {
        Circle()
            .strokeBorder(Color(hex: "#D1D5DB"), lineWidth: 1)
            .frame(width: 20, height: 20)
            .overlay(Circle().fill(Color(hex: "#3A6BB2")).opacity(isChecked ? 1 : 0))
    }
}
