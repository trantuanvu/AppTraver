//
//  LogInBookingListSectionView.swift
//  Eluxia
//
//  Created by admin on 14/11/25.
//

import SwiftUI

struct LogInBookingListSectionView: View {
    
    @EnvironmentObject var appRouter: AppRouter
    
    var body: some View {
        Button(action: {
            // Define action for Login here
            appRouter.state = .login(source: .bookingConfirmation)
           // appRouter.state = AppState.login(source: LoginSource.bookingConfirmation)
        }) {
            HStack {
                Image("avatar")
                    .resizable()
                    .frame(width: 25, height: 25)
                
                Text("Log in now to see your booking list")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image( "navi_login")
                    .resizable()
                    .frame(width: 16, height: 16)
            }
            .padding()
            .background(LinearGradient(gradient: Gradient(colors: [Color(hex: "#A9D3FF"),
                                                                   Color(hex: "#4FAFE8"),
                                                                 //  Color(hex: "#345091")
                                                                  ]
                                                         ),
                                       startPoint: .top, endPoint: .bottom))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .frame(height: 48)
    }
}
