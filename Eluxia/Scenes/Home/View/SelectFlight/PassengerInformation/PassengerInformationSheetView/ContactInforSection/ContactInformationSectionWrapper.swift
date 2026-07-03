//
//  ContactInformationSectionWrapper.swift
//  Eluxia
//
//  Created by admin on 18/3/26.
//

import Foundation

import SwiftUI

struct ContactInformationSectionWrapper: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var appRouter: AppRouter
    @EnvironmentObject var userSession: UserSession

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

            // ✅ TITLE NẰM NGOÀI (GIỐNG PASSENGER)
            Text("Contact information")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(hex: "#0F1330"))

            // ✅ CONTENT
            if passengerVM.isContactSaved {
                ContactInformationSummaryCard()
            } else {
                ContactInformationSection()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
