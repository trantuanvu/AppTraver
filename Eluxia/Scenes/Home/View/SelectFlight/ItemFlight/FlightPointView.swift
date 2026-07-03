//
//  FlightPointView.swift
//  Eluxia
//
//  Created by admin on 18/9/25.
//

import SwiftUI

struct FlightPointView: View {
    let date: String
    let time: String
    let city: String
    let code: String
    var context: FlightCardContext = .yourFlight   // ⬅️ thêm context, default cũ
    
    var body: some View {
        //4
        VStack(spacing: 5) {
            Text(date)
                .font(.system(size: 10,weight: .semibold))
                .foregroundColor(Color(hex: "#71717A"))
//            
//            Text(time)
//                .font(.system(size: 18, weight: .semibold))
//                .foregroundColor(Color(hex: "#0F1330"))
            
            Group {
                           if context == .passengerInfo {
                               Text("(\(code))")
                                   .font(.system(size: 18, weight: .semibold))
                                   .foregroundColor(Color(hex: "#0F1330"))
                           } else {
                               Text(time)
                                   .font(.system(size: 18, weight: .semibold))
                                   .foregroundColor(Color(hex: "#0F1330"))
                           }
                       }
            

            
            Text(context == .passengerInfo ? "\(city)" : "\(city) (\(code))")
                          .font(.system(size: 10, weight: .medium))
                          .foregroundColor(Color(hex: "#71717A"))
                          .lineLimit(1)
                          .minimumScaleFactor(0.65)
                          .allowsTightening(true)
                          .layoutPriority(1)

                        
            
        }
       // .frame(width: 80)
        .frame(minWidth: 92, idealWidth: 100, maxWidth: 120)
    }
}
