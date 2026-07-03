//
//  ActionButtonsBar.swift
//  Eluxia
//
//  Created by admin on 14/9/25.
//

import SwiftUI

// MARK: - Action Buttons Bar
struct ActionButtonsBar: View {
    var onChangeFlight: () -> Void
    var onFilter: () -> Void
    var onSort: () -> Void
    /// NEW: pass the current selected filter count
     var selectedFilterCount: Int = 0
    
    var body: some View {
        HStack(spacing: 12) {
            Button(action: onChangeFlight) {
                HStack(spacing: 6) {
                    Image("search_flight")
                        .resizable()
                        .frame(width: 16, height: 16)
                    Text("Change flight")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "#3F95DB"))
                }
                .frame(width: 115, height: 40)
                .background(Color(hex: "#ECF4FB"))
                .cornerRadius(12)
            }
            
   
            // ✅ Filter button with badge
                FilterButton(count: selectedFilterCount, onTap: onFilter)
          

            
            Button(action: onSort) {
                HStack(spacing: 6) {
                    Image("sort")
                        .resizable()
                        .frame(width: 16, height: 16)
                    Text("Sort")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "#F59E0B"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(minWidth: 80)
                .background(Color.white.opacity(0.9))
                .cornerRadius(12)
            }
        }
      //  .padding(.horizontal, 16)
    }
}


