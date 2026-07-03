//
//  UserSession.swift
//  Eluxia
//
//  Created by admin on 25/12/25.
//


import Foundation
import SwiftUI



@MainActor
final class UserSession: ObservableObject {

    @Published var isLoggedIn: Bool = false
    @Published var userName: String = ""
    @Published var userEmail: String = ""
  
    
    func clear() {
           isLoggedIn = false
           userName = ""
           userEmail = ""
       }

    init() {
        restoreSession()
    }

    func login(from data: VerifyOtpNewResponseData) {
        clear()
        isLoggedIn = true
        userName = data.userName ?? ""
        userEmail = data.userEmail ?? ""

        UserDefaults.standard.set(isLoggedIn, forKey: "isLoggedIn")
        UserDefaults.standard.set(userName, forKey: "userName")
        UserDefaults.standard.set(userEmail, forKey: "userEmail")
    }

    func restoreSession() {
        let loggedIn = UserDefaults.standard.bool(forKey: "isLoggedIn")

        guard loggedIn else { return }

        isLoggedIn = true
        userName = UserDefaults.standard.string(forKey: "userName") ?? ""
        userEmail = UserDefaults.standard.string(forKey: "userEmail") ?? ""
    }

    func logout() {
        isLoggedIn = false
        userName = ""
        userEmail = ""

        UserDefaults.standard.removeObject(forKey: "isLoggedIn")
        UserDefaults.standard.removeObject(forKey: "userName")
        UserDefaults.standard.removeObject(forKey: "userEmail")

//        Task {
//                    await TokenManager.shared.clearTokens()
//            }
        
    }

    var avatarLetter: String {
        userName.first.map { String($0).uppercased() } ?? "U"
    }
}
