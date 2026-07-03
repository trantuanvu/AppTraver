//
//  BookingRouter.swift
//  Eluxia
//
//  Created by admin on 12/9/25.
//

import Foundation

final class BookingRouter: ObservableObject {
    @Published var path: [BookingRoute] = []
}

enum BookingRoute: Hashable {
    case selectFlight(vm: SelectFlightViewModel)
    case yourFlight(FlightItem)
    case yourFlightDepart(FlightItem)           // ⬅️ NEW: up-price cho chiều đi (round-trip)
    case yourFlightReturn(FlightItem)           // ⬅️ NEW: up-price cho chiều về (round-trip)
    case passengerInfo
    case returnFlight(outbound: FlightItem)
    case payment
    case bookingConfirmation(String)
    case myProfile
    case deleteAccount
    case verifyDeleteAccount
    case accountDeleted
 
}

extension BookingRouter {
    func popToSelectFlight() {
        if let idx = path.lastIndex(where: {
            if case .selectFlight = $0 { return true } else { return false }
        }) {
            path.removeLast(path.count - (idx + 1))
        } else {
            path.removeAll()
        }
    }
}

extension BookingRouter {
    func popToBookingConfirmation() {
        if let idx = path.lastIndex(where: {
            if case .bookingConfirmation(_) = $0 { return true } else { return false }
        }) {
            path.removeLast(path.count - (idx + 1))
        }
    }
}
