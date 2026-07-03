//
//  AppRouter.swift
//  Eluxia
//
//  Created by admin on 12/8/25.
//

import Foundation
import SwiftUI

class AppRouter: ObservableObject {
    @Published var state: AppState = .tutorial
    @Published var activeTab: AppTab = .home  // 🔥 FIX
   
}

enum AppState {
    case tutorial
    case login(source: LoginSource)
    case home
    case splash
    case booking
    case bookingconfirmation
   
    
}


enum AppTab: String, CaseIterable {
    
    case home = "Home"
    case bookings = "Bookings"
    case myBookings = "Discount"
    case account = "Account"
    
    var systemImage: String {
        switch self {
        case .home: return "home"
        case .bookings: return "bookings"
        case .myBookings: return "discount"
        case .account: return "account"
        }
    }
    
    var systemImage_active: String {
        switch self {
        case .home: return "home_active"
        case .bookings: return "bookings_active"
        case .myBookings: return "discount_active"
        case .account: return "account_active"
        }
    }
}

enum LoginSource {
    case home
    case passengerInfo
    case account
    case myBookings
    case bookingConfirmation
}
