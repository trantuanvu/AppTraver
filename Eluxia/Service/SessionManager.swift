//
//  SessionManager.swift
//  KFly
//
//  Created by admin on 21/6/26.
//

enum SessionEvent {
    case accountDeleted
    case sessionExpired
    case forceLogout
}

import Foundation

@MainActor
final class SessionManager: ObservableObject {

    static let shared = SessionManager()

    @Published var event: SessionEvent?

    func forceLogout() {
        event = .forceLogout
    }

    func accountDeleted() {
        event = .accountDeleted
    }

    func sessionExpired() {
        event = .sessionExpired
    }
}
