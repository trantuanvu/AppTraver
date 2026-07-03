//
//  FlightSortHeaderView.swift
//  Eluxia
//
//  Created by admin on 23/4/26.
//

import SwiftUI

struct FlightSortHeaderView: View {
    @EnvironmentObject var vm: SelectFlightViewModel

    var onTap: () -> Void

    var body: some View {
        HStack(spacing: 6) {

            Image("sort")
                .resizable()
                .frame(width: 16, height: 16)
                .foregroundColor(Color(hex: "#3A6BB2"))

            Text(vm.selectedSort)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "#3A6BB2"))

            
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
    }
}
