//
//  TabTop.swift
//  Eluxia
//
//  Created by admin on 28/8/25.
//

import Foundation
enum TabTop: String,CaseIterable,Hashable {
    case oneWay = "One way"
    case roundTrip = "Round trip"
    case multiCity = "Multi-city"
 
    
    var systemImage:String {
        switch self {
        case .oneWay:
            return "oneway"
        case.roundTrip:
            return "roundtrip"
        case .multiCity:
            return "multi_city"
       
        }
    }
    
    var systemImage_active:String {
        switch self {
        case .oneWay:
            return "oneway_active"
        case.roundTrip:
            return "roundtrip_active"
        case .multiCity:
            return "multi_city_active"
      
            
        }
    }
    
    var index: Int {
        return TabTop.allCases.firstIndex(of: self) ?? 0
    }
}

