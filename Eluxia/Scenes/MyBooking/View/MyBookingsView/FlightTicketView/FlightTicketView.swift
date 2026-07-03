//
//  FlightTicketView.swift
//  Eluxia
//
//  Created by admin on 4/2/26.
//

import SwiftUI

struct FlightTicketView: View {
    let flight: MyBookingFlightItem
    let isLast: Bool

    var body: some View {
        ZStack {
            TicketBackground3D_1(
                dividerRatio: 0.55,
                dividerColor: Color(hex: "#D1D5DB")
            )

            FlightRowView(flight: flight)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, isLast ? 0 : 12) // spacing giữa vé
    }
}
