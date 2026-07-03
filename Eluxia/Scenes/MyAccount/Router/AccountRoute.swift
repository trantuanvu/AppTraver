//
//  AccountRoute.swift
//  Eluxia
//
//  Created by admin on 30/5/26.
//

import Foundation

enum AccountRoute: Hashable {
    case editProfile
    case deleteAccount
}

@MainActor
final class AccountRouter: ObservableObject {

    @Published var path: [AccountRoute] = []

    func push(_ route: AccountRoute) {

        guard path.last != route else { return }

        path.append(route)
    }

    func pop() {

        print("POP BEFORE:", path)

        guard !path.isEmpty else { return }

        path.removeLast()

        print("POP AFTER:", path)
    }

    func popToRoot() {
        path.removeAll()
    }
}

 
extension AccountRouter {
    func resetIfNeeded() {
        guard !path.isEmpty else { return }

        DispatchQueue.main.async {
            self.path.removeAll()
        }
    }
}
