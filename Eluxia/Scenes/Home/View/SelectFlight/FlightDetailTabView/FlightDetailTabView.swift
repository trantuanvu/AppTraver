

import SwiftUI

struct FlightDetailTabView: View {
    let flights: [FlightItemTabDetail]
    @Binding var selectedFlight: FlightItemTabDetail?
  
    var onDone: (() -> Void)? = nil   // callback khi bấm nút Done
    
    var body: some View {
        VStack(spacing: 16) {
            ScrollView {
                LazyVStack(spacing: 24) {
                    ForEach(flights) { flight in
                        FlightDetailItemView(flight: flight)
                            .onTapGesture {
                                selectedFlight = flight
                            }
                    }
                }
              
                .padding(.horizontal, 10)
                .padding(.top, 20)
                .padding(.bottom, 60) // chừa khoảng trống cho nút Done
            }
            
            // MARK: - Done Button
            Button(action: {
                onDone?()
            }) {
                Text("Done")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Color(hex: "#3A6BB2"))
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
       
    }
}
