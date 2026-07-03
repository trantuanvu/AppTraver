//
//  AirlineCabinTag.swift
//  Eluxia
//
//  Created by admin on 23/9/25.
//

import SwiftUI

struct AirlineCabinTag: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: "#345091")))
            .fixedSize()
    }
}
