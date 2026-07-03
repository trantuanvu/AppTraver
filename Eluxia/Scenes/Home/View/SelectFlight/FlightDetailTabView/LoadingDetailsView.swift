//
//  LoadingDetailsView.swift
//  Eluxia
//
//  Created by admin on 10/10/25.
//

import SwiftUI
import SDWebImageSwiftUI


enum LoadingState {
    case flightDetails
    case price
    case fareRules
    case extraServices   // [NEW]
}


struct LoadingDetailsView: View {
    var loadingState: LoadingState   // Truyền giá trị trạng thái vào
    
    var body: some View {
        HStack(spacing: 12) {
            if let path = Bundle.main.path(forResource: "airplane", ofType: "gif"),
               let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                AnimatedImage(data: data)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
            } else {
                ProgressView().frame(width: 60, height: 60)
            }
            
            // Hiển thị Text dựa trên `loadingState`
            Text(loadingText(for: loadingState))
                .font(.system(size: 24, weight: .semibold))
        }
        .padding(.vertical, 24)
    }
    
    private func loadingText(for state: LoadingState) -> String {
        switch state {
        case .flightDetails:
            return "Loading Flight details ..."
        case .price:
            return "Loading Price details..."
        case .fareRules:
            return "Loading fare rules..."
        case .extraServices: return "Loading extra services..."   // [NEW]
        }
    }
}
