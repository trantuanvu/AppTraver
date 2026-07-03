//
//  Tab.swift
//  Eluxia
//
//  Created by admin on 26/8/25.
//

import Foundation
// Raw value Used as Tab Title
enum Tab: String,CaseIterable {
    case home = "Home"
    case bookings = "Bookings"
    case discount = "Discount"
    case account = "Account"
    
    var systemImage:String {
        switch self {
        case .home:
            return "home"
        case.bookings:
            return "bookings"
        case .discount:
            return "discount"
        case .account:
            return "account"
            
        }
    }
    
    var systemImage_active:String {
        switch self {
        case .home:
            return "home_active"
        case.bookings:
            return "bookings_active"
        case .discount:
            return "discount_active"
        case .account:
            return "account_active"
            
        }
    }
    
    var index: Int {
        return Tab.allCases.firstIndex(of: self) ?? 0
    }
}

