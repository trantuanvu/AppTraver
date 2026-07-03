//
//  TimeAndDateView.swift
//  Eluxia
//
//  Created by admin on 20/9/25.
//

import SwiftUI

struct TimeAndDateView: View {
    let time: String
    let date: String
    
    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            Text(time)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(hex: "0F1330"))
            Text(date)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "0F1330"))
        }
    }
}
