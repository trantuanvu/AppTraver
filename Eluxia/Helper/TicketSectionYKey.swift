//
//  TicketSectionYKey.swift
//  Eluxia
//
//  Created by admin on 4/2/26.
//

import Foundation
import SwiftUI

struct TicketSectionYKey: PreferenceKey {
    static var defaultValue: [CGFloat] = []
    static func reduce(value: inout [CGFloat], nextValue: () -> [CGFloat]) {
        value.append(contentsOf: nextValue())
    }
}
