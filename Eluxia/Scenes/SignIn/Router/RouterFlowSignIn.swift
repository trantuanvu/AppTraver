//
//  RouterFlowSignIn.swift
//  Eluxia
//
//  Created by admin on 11/8/25.
//

import SwiftUI

enum RouterFlowSignIn: Hashable {
    case signInwithPassword
    case signInwithOTP
    case congratulation
    case forgotPassword
    case setNewPassword
}

enum TitleCongratulations: String, CaseIterable,Identifiable {
    case otp
    case newPassword
    case signInPassword
    
    var id: String { rawValue }
    
    var title: String {
        
        switch self {
        case .otp:
            return "Sign in with OTP"
        case .newPassword:
            return "Set new password"
        case .signInPassword:
            return "Sign in with password"
            
        }
    }
}



