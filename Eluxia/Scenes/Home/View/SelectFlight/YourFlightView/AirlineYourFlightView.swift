////
////  AirportYourFlightView.swift
////  Eluxia
////
////  Created by admin on 23/9/25.
////
//
//import SwiftUI
//
//
//
//struct AirlineYourFlightView: View {
//    @EnvironmentObject var selectVM: SelectFlightViewModel
//    @EnvironmentObject var homeVM: HomeViewModel
//
//    let logo: String
//    let name: String
//    let agency: String
//    let cabin: String
//    var context: FlightCardContext = .yourFlight   // 👈
//
//    var body: some View {
//        HStack {
//            VStack(alignment: .leading, spacing: 4) {
//                HStack {
//                    Image(logo)
//                        .resizable()
//                        .scaledToFit()
//                        .frame(maxWidth: 40, maxHeight: 24)
//                        .clipped()
//                    Text(name)
//                        .font(.system(size: 14, weight: .semibold))
//                        .foregroundColor(Color(hex: "#0F1330"))
//                }
//                Text(agency)
//                    .font(.system(size: 12))
//                    .foregroundColor(Color.gray)
//            }
//
//            Spacer()
//
//            VStack(alignment: .trailing, spacing: 6) {
//                if let tag = tagText() {
//                    Text(tag)
//                        .font(.system(size: 12, weight: .medium))
//                        .foregroundColor(.white)
//                        .padding(.horizontal, 10)
//                        .padding(.vertical, 4)
//                        .background(context.tagColor) // 👈 dùng context
//                        .cornerRadius(8)
//                }
//
//                Text(cabin)
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//        }
//    }
//
//    private func tagText() -> String? {
//        switch homeVM.tripType {
//        case .oneWay:
//            return "Depart"
//        case .roundTrip:
//            return selectVM.isDepartFlight ? "Depart" : "Return"
//        default:
//            return nil
//        }
//    }
//}





// AirlineYourFlightView.swift
import SwiftUI
import SDWebImageSwiftUI

struct AirlineYourFlightView: View {
    @EnvironmentObject var selectVM: SelectFlightViewModel
    @EnvironmentObject var homeVM: HomeViewModel

    let logo: String   // URL
    let name: String
    let agency: String
    let cabin: String
    var context: FlightCardContext = .yourFlight

    private let fallbackAsset = "air_asia_logo"

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Group {
                        if let url = URL(string: logo), !logo.isEmpty {
                            WebImage(url: url) { img in
                                img.resizable().scaledToFit()
                            } placeholder: {
                                Image(fallbackAsset).resizable().scaledToFit()
                            }
                        } else {
                            Image(fallbackAsset).resizable().scaledToFit()
                        }
                    }
                    .frame(maxWidth: 40, maxHeight: 24)

                    Text(name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))
                }

                if !agency.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(agency)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                if let tag = tagText() {
                    Text(tag)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(context.tagColor)
                        .cornerRadius(8)
                }

                Text(cabin)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
    }

    private func tagText() -> String? {
        switch homeVM.tripType {
        case .oneWay:     return "Depart"
        case .roundTrip:  return selectVM.isDepartFlight ? "Depart" : "Return"
        }
    }
}

