//
//  CityAirportView.swift
//  Eluxia
//
//  Created by admin on 20/9/25.
//

import SwiftUI

struct CityAirportView: View {
    let city: String
    let code: String
    let airport: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(city) (\(code))")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(hex: "0F1330"))
            Text(airport)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "0F1330"))
        }
    }
}
