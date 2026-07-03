//
//  CancelSummarySectionView.swift
//  Eluxia
//
//  Created by admin on 4/12/25.
//

import SwiftUI

struct CancelSummarySectionView: View {
    @ObservedObject var vm: CancelBookingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Cancellation summary")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(hex: "#0F172A"))

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Flights selected")
                    Spacer()
                    Text("\(vm.selectedFlightsCount)")
                }

                HStack {
                    Text("Total cancellation fees of airlines")
                    Spacer()
                    Text(vm.totalCancellationFeeText)
                        .foregroundColor(
                            vm.hasCancellationFee
                            ? Color(hex: "#EF4444")   // có fee → đỏ
                            : Color(hex: "#0F172A")   // = 0 → dấu "-" màu đen
                        )
                }

                
            }
            .font(.system(size: 13))
            .foregroundColor(Color(hex: "#475569"))

            Divider()
                .padding(.vertical, 4)

            HStack {
                Text("Estimated refund")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "#0F172A"))
                Spacer()
                Text(vm.estimatedRefundText)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(hex: "#16A34A"))
            }
        }
    }
}
