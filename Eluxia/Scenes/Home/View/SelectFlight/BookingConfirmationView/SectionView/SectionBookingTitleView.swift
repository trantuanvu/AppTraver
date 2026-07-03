//
//  SectionBookingTitleView.swift
//  Eluxia
//
//  Created by admin on 14/11/25.
//

import SwiftUI

struct SectionBookingTitleView: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.system(size: 20, weight: .semibold))
            .foregroundColor(Color(hex: "#1E293B"))
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
