//
//  MyBookingsSearchButton.swift
//  Eluxia
//
//  Created by admin on 27/11/25.
//

import SwiftUI

struct MyBookingsSearchButton: View {
    @EnvironmentObject var vm: MyBookingsViewModel

    var body: some View {
        HStack {
            Spacer()
            Button {
//                vm.onTapSearch()
                withAnimation(nil) {
                        vm.onTapSearch()
                    }
                
            } label: {
                HStack(spacing: 8) {
                    Image("search_BK")
                        .resizable()
                        .frame(width: 16, height: 16)

                    Text("Search bookings")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: 220) // không full màn, giống hình
                .frame(height: 48)
                .background(Color(hex: "#345091"))
                .cornerRadius(12)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
    }
}
