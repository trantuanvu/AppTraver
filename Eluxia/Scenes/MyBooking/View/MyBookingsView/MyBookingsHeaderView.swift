//
//  MyBookingsHeaderView.swift
//  Eluxia
//
//  Created by admin on 27/11/25.
//

import SwiftUI

struct MyBookingsHeaderView: View {
    var body: some View {
        Text("My booking")
            .font(.system(size: 30, weight: .semibold))
            .foregroundColor(Color(hex: "#345091"))
            .padding(.top, 16)
            .padding(.horizontal, 16)
    }
}
