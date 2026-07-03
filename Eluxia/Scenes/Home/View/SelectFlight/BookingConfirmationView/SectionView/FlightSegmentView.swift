////
////  FlightSegmentView.swift
////  Eluxia
////
////  Created by admin on 14/11/25.
////
//
import SwiftUI

struct FlightSegmentView: View {
    let segment: FlightSegment1

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {

            HStack {
                Text("Departure: \(segment.departureTime)")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color(hex: "#6B7280"))
                Spacer()
                Text("Arrival: \(segment.arrivalTime)")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color(hex: "#6B7280"))
            }

            HStack {

                Spacer()

            }
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.white))
        .shadow(radius: 2)
    }
}
