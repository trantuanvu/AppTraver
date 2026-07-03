//
//  MyBookingFilterStatus.swift
//  Eluxia
//
//  Created by admin on 27/11/25.
//

// MyBookingFilterStatus.swift

import Foundation

public enum MyBookingFilterStatus: String, CaseIterable, Identifiable {
    case processing = "PROCESSING"
    case booked     = "BOOKED"
    case confirm    = "CONFIRMED"
    case completed  = "COMPLETED"
    case cancelled  = "CANCELLED"

    public var id: String { rawValue }

    /// Text cho UI (tab, button)
    public var uiTitle: String {
        switch self {
        case .processing: return "Processing"
        case .booked:     return "Booked"
        case .confirm:    return "Confirmed"
        case .completed:  return "Completed"
        case .cancelled:  return "Cancelled"
        }
    }
}

