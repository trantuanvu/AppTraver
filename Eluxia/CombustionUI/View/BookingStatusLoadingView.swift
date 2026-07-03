//
//  BookingStatusLoadingView.swift
//  Eluxia
//
//  Created by admin on 17/11/25.
//

import SwiftUI

struct BookingStatusLoadingView: View {
    
    let status: String?

      var body: some View {
          Group {
              if status == "CONFIRMED" {
                  ConfirmCheckIcon()
              } else {
                  // ProcessingSpinnerIcon()  // ❌ bỏ cái cũ
                  ProcessingBarSpinnerIcon()  // ✅ spinner bars quay
              }
          }
      }
}


