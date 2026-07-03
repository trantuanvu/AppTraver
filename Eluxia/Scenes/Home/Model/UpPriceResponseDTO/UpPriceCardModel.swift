//
//  UpPriceCardModel.swift
//  Eluxia
//
//  Created by admin on 14/10/25.
//


// UpPriceCardModel.swift
import Foundation

struct UpPriceCardModel: Identifiable, Hashable {
    let id: String

    let airlineLogo: String
    let airlineName: String
    let cabinName: String

    let departDateText: String
    let departTimeText: String
    let departCity: String
    let departCode: String

    let arriveDateText: String
    let arriveTimeText: String
    let arriveCity: String
    let arriveCode: String

    let stops: Int
    let stopDurationText: String

    let avgPriceText: String       // ví dụ “$95.33”
    let totalPrice: Double?
    let currency: String

    // tiện cho UI cũ (nếu cần)
    var stopsText: String {
        if stops <= 0 { return "Direct" }
        if stops == 1 { return "1 stop" }
        return "\(stops) stops"
    }
}
